import SwiftUI
import WidgetKit

// MARK: - App model: auth, refresh loop, demo mode

@MainActor
final class AppModel: ObservableObject {
    @Published var token: String
    @Published var apiKey: String
    @Published var interval: Int
    @Published var isDemo: Bool
    @Published var snapshot: Snapshot?
    @Published var statusOK: Bool?
    @Published var statusText: String?
    @Published var errorDetail: String?

    let store = SnapshotStore.shared
    private var timer: Timer?

    init() {
        token = store.token ?? ""
        apiKey = store.apiKey ?? ""
        interval = store.intervalMin
        isDemo = store.isDemo
        snapshot = store.snapshot
        store.setLang(L10n.current)
        store.touch()
        scheduleTimer()
        Task { await refresh(force: false) }
    }

    // ── auth ────────────────────────────────────────────────────
    func saveAuth() {
        store.setLang(L10n.current)
        store.setAuth(token: token, apiKey: apiKey)
        Task { await refresh(force: true) }
    }

    // ── refresh ─────────────────────────────────────────────────
    func refresh(force: Bool) async {
        if isDemo {
            sync()
            return
        }
        await store.refreshIfStale(force: force)
        sync()
        if let err = store.lastError {
            statusOK = false
            statusText = (err.contains("401") || err.contains("403"))
                ? L10n.t(.statusAuthFail)
                : L10n.t(.statusNetworkFail)
            errorDetail = err
        } else if store.snapshot != nil {
            statusOK = true
            statusText = L10n.t(.statusOk)
            errorDetail = nil
        } else {
            statusOK = nil
            statusText = L10n.t(.statusNoAuth)
            errorDetail = nil
        }
        WidgetCenter.shared.reloadAllTimelines()
    }

    func sync() {
        snapshot = store.snapshot
    }

    // ── demo ────────────────────────────────────────────────────
    func setDemo(_ on: Bool) {
        store.setDemo(on)
        if on {
            store.save(SampleData.snapshot())
            statusOK = true
            statusText = L10n.t(.statusOk)
            errorDetail = nil
        } else {
            Task { await refresh(force: true) }
        }
        sync()
        WidgetCenter.shared.reloadAllTimelines()
    }

    // ── interval ────────────────────────────────────────────────
    func setInterval(_ minutes: Int) {
        interval = minutes
        store.setInterval(minutes)
        scheduleTimer()
    }

    private func scheduleTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: TimeInterval(interval) * 60,
                                     repeats: true) { [weak self] _ in
            Task { await self?.refresh(force: false) }
        }
    }
}
