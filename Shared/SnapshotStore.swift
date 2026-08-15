import Foundation

// MARK: - Snapshot store
// File-based shared state, exchanged between the host app and the widget
// extension via ~/Library/Application Support/deepseek-stats/state.json.
//
// Why files and not UserDefaults(suiteName:)? An ad-hoc signed (no Apple team)
// sandboxed process deadlocks on cfprefsd/containermanagerd calls for group
// containers on macOS 26, so App-Group UserDefaults is unusable here. Plain
// file I/O inside the sandbox home works fine.

final class SnapshotStore {
    static let shared = SnapshotStore()

    /// Bump to force a fresh fetch after the state format changes.
    private static let currentSchema = 2

    struct Persisted: Codable {
        var schemaVersion: Int = 0
        var snapshot: Snapshot?
        var token: String?
        var apiKey: String?
        var interval: Int = 15
        var lang: String?
        var launchedAt: Date?
    }

    private static let fileName = "state.json"
    private static let subdir = "Library/Application Support/deepseek-stats"
    private static let extContainer =
        "Library/Containers/com.kolyhov.DeepSeekStats.WidgetExtension/Data"

    /// Candidate locations of the state file for THIS process.
    /// App (non-sandboxed): real home + the extension's sandbox container.
    /// Extension (sandboxed): its (possibly container-mapped) home.
    private var candidateDirs: [URL] {
        let home = URL(fileURLWithPath: NSHomeDirectory())
        var dirs = [home.appendingPathComponent(Self.subdir)]
        let extDir = home
            .appendingPathComponent(Self.extContainer)
            .appendingPathComponent(Self.subdir)
        if !dirs.contains(extDir) { dirs.append(extDir) }
        return dirs
    }

    private var state: Persisted {
        didSet { persist() }
    }

    /// True when the persisted state was written by an older version;
    /// the next refresh is forced so stale (e.g. demo) snapshots get replaced.
    private var needsForcedRefresh = false

    private(set) var lastError: String?

    init() {
        state = Self.load()
        if state.schemaVersion != Self.currentSchema {
            state.schemaVersion = Self.currentSchema
            needsForcedRefresh = true
        }
    }

    // ── persisted accessors ────────────────────────────────────
    var snapshot: Snapshot? { state.snapshot }
    var token: String? { state.token }
    var apiKey: String? { state.apiKey }
    var intervalMin: Int { state.interval > 0 ? state.interval : 15 }
    var lang: Lang? { state.lang.flatMap { Lang(rawValue: $0) } }

    func touch() { state.launchedAt = Date() }

    func setAuth(token: String?, apiKey: String?) {
        if let t = token, !t.isEmpty {
            state.token = DeepSeekClient.extractToken(t)
        } else {
            state.token = nil
        }
        if let k = apiKey, !k.isEmpty {
            state.apiKey = k
        } else {
            state.apiKey = nil
        }
    }

    func setInterval(_ minutes: Int) { state.interval = minutes }

    func setLang(_ l: Lang) { state.lang = l.rawValue }

    func save(_ snap: Snapshot) { state.snapshot = snap }

    // ── persistence ────────────────────────────────────────────
    private static func load() -> Persisted {
        for dir in sharedDirsForLoad() {
            let url = dir.appendingPathComponent(fileName)
            if let data = try? Data(contentsOf: url),
               let s = try? JSONDecoder().decode(Persisted.self, from: data) {
                return s
            }
        }
        return Persisted()
    }

    private static func sharedDirsForLoad() -> [URL] {
        let home = URL(fileURLWithPath: NSHomeDirectory())
        var dirs = [home.appendingPathComponent(subdir)]
        let extDir = home
            .appendingPathComponent(extContainer)
            .appendingPathComponent(subdir)
        if !dirs.contains(extDir) { dirs.append(extDir) }
        return dirs
    }

    private func persist() {
        let data = (try? JSONEncoder().encode(state)) ?? Data()
        for dir in candidateDirs {
            try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
            try? data.write(to: dir.appendingPathComponent(Self.fileName))
        }
    }

    // ── refresh ────────────────────────────────────────────────
    func refreshIfStale(force: Bool = false) async {
        let hasToken = token.map { !$0.isEmpty } ?? false
        let hasKey = apiKey.map { !$0.isEmpty } ?? false
        guard hasToken || hasKey else { return }

        var doForce = force
        if needsForcedRefresh {
            needsForcedRefresh = false
            doForce = true
        }

        if !doForce, let s = snapshot, Date().timeIntervalSince(s.fetchedAt) < 600 {
            return
        }

        do {
            let months = DeepSeekClient.requiredMonths()
            var summary: SummaryData?
            var monthList: [MonthUsage] = []
            var apiBal: [Wallet]?

            if hasToken, let t = token {
                summary = try await DeepSeekClient.summary(token: t)
                for m in months {
                    let usage = try await DeepSeekClient.monthUsage(year: m.year, month: m.month, token: t)
                    let cost = try await DeepSeekClient.monthCost(year: m.year, month: m.month, token: t)
                    monthList.append(MonthUsage(year: m.year, month: m.month,
                                                days: DeepSeekClient.merge(usage: usage, cost: cost)))
                }
            }
            if hasKey, let k = apiKey, !k.isEmpty {
                apiBal = try? await DeepSeekClient.apiBalance(apiKey: k)
            }

            let snap = Snapshot(fetchedAt: Date(),
                                summary: summary ?? snapshot?.summary,
                                months: monthList.isEmpty ? (snapshot?.months ?? []) : monthList,
                                apiBalance: apiBal ?? snapshot?.apiBalance)
            save(snap)
            lastError = nil
        } catch {
            lastError = error.localizedDescription
        }
    }
}
