import Foundation

// MARK: - Day keys
// The DeepSeek platform buckets usage by day in Asia/Shanghai time.
// We use the same timezone so widgets match the web panel.

enum DayKey {
    static let tz = TimeZone(identifier: "Asia/Shanghai")!

    static var cal: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = tz
        return c
    }

    static let fmt: DateFormatter = {
        let f = DateFormatter()
        f.calendar = cal
        f.timeZone = tz
        f.dateFormat = "yyyy-MM-dd"
        return f
    }()

    static func key(_ date: Date) -> String { fmt.string(from: date) }
    static func todayKey() -> String { key(Date()) }

    static func offset(_ base: String, by days: Int) -> String? {
        guard let d = fmt.date(from: base) else { return nil }
        return key(cal.date(byAdding: .day, value: days, to: d)!)
    }

    static func daysAgoKey(_ n: Int) -> String { offset(todayKey(), by: -n) ?? todayKey() }

    static func date(_ key: String) -> Date? { fmt.date(from: key) }

    static func weekday(_ key: String) -> Int? {
        guard let d = date(key) else { return nil }
        return cal.component(.weekday, from: d)
    }

    static func dayOfMonth(_ key: String) -> Int? {
        guard let d = date(key) else { return nil }
        return cal.component(.day, from: d)
    }
}

// MARK: - Data models

struct Wallet: Codable, Equatable {
    var currency: String
    var balance: Double
}

struct SummaryData: Codable, Equatable {
    var normal: [Wallet]
    var bonus: [Wallet]
    var monthlyTokens: Int
    var monthlyCost: Double

    var mainCurrency: String { normal.first?.currency ?? "CNY" }
    var mainBalance: Double { normal.first?.balance ?? 0 }
    var bonusBalance: Double { bonus.first?.balance ?? 0 }
}

struct ModelDayUsage: Codable, Equatable {
    var model: String
    var prompt: Int
    var completion: Int
    var cacheHit: Int
    var cacheMiss: Int
    var cost: Double

    var total: Int { prompt + completion }
}

struct DayUsage: Codable, Equatable {
    var key: String
    var models: [ModelDayUsage]

    var totalTokens: Int { models.reduce(0) { $0 + $1.total } }
    var totalCost: Double { models.reduce(0) { $0 + $1.cost } }

    func model(_ name: String) -> ModelDayUsage? {
        models.first { $0.model == name }
    }
}

struct MonthUsage: Codable, Equatable {
    var year: Int
    var month: Int
    var days: [DayUsage]
}

struct Snapshot: Codable, Equatable {
    var fetchedAt: Date
    var summary: SummaryData?
    var months: [MonthUsage]
    var apiBalance: [Wallet]?

    // ── lookups ────────────────────────────────────────────────
    func day(_ key: String) -> DayUsage? {
        for m in months {
            if let d = m.days.first(where: { $0.key == key }) { return d }
        }
        return nil
    }

    /// Continuous day keys [ending-count+1 ... ending], oldest first.
    func dayKeys(ending: String, count: Int) -> [String] {
        var keys: [String] = []
        var k = ending
        for _ in 0..<count {
            keys.append(k)
            guard let prev = DayKey.offset(k, by: -1) else { break }
            k = prev
        }
        return keys.reversed()
    }

    func weekDays(ending: String = DayKey.todayKey()) -> [(key: String, day: DayUsage?)] {
        dayKeys(ending: ending, count: 7).map { ($0, day($0)) }
    }

    func last30(ending: String = DayKey.todayKey()) -> [(key: String, day: DayUsage?)] {
        dayKeys(ending: ending, count: 30).map { ($0, day($0)) }
    }

    func totals(_ days: [(key: String, day: DayUsage?)]) -> (tokens: Int, cost: Double) {
        var t = 0
        var c = 0.0
        for (_, d) in days {
            if let d { t += d.totalTokens; c += d.totalCost }
        }
        return (t, c)
    }

    /// Per-model aggregation over a day window, sorted by tokens desc.
    func perModel(_ days: [(key: String, day: DayUsage?)]) -> [(model: String, tokens: Int, cost: Double)] {
        var map: [String: (Int, Double)] = [:]
        for (_, d) in days {
            guard let d else { continue }
            for m in d.models {
                let cur = map[m.model] ?? (0, 0)
                map[m.model] = (cur.0 + m.total, cur.1 + m.cost)
            }
        }
        return map.map { ($0.key, $0.value.0, $0.value.1) }
            .sorted { $0.tokens > $1.tokens }
    }

    /// Today's data (Asia/Shanghai day).
    var today: DayUsage? { day(DayKey.todayKey()) }

    var balanceWallets: [Wallet] {
        if let s = summary, !s.normal.isEmpty { return s.normal }
        return apiBalance ?? []
    }

    var mainCurrency: String { summary?.mainCurrency ?? apiBalance?.first?.currency ?? "CNY" }
    var mainBalance: Double { summary?.mainBalance ?? apiBalance?.first?.balance ?? 0 }
    var bonusBalance: Double { summary?.bonusBalance ?? 0 }
}

// MARK: - Widget kind

struct WidgetKindInfo {
    static func displayName(_ raw: String) -> String {
        // Combined entries like "deepseek-chat & deepseek-reasoner"
        if raw.contains("&") {
            return raw.split(separator: "&")
                .map { $0.trimmingCharacters(in: .whitespaces) }
                .filter { !$0.isEmpty }
                .map(displayName)
                .joined(separator: " & ")
        }
        switch raw {
        case "deepseek-chat": return "DeepSeek-V3"
        case "deepseek-reasoner": return "DeepSeek-R1"
        case "deepseek-chat-2501": return "DeepSeek-V3"
        case "deepseek-reasoner-2501": return "DeepSeek-R1"
        default:
            let parts = raw.split(separator: "-").map(String.init)
            if parts.count <= 1 { return raw }
            let known: Set<String> = ["deepseek", "ds"]
            if let first = parts.first, known.contains(first.lowercased()) {
                return parts.map { $0.prefix(1).uppercased() + $0.dropFirst() }.joined(separator: " ")
            }
            return raw
        }
    }
}
