import Foundation

// MARK: - Sample data (demo mode + gallery preview)

enum SampleData {
    /// Deterministic, realistic-looking 35 days of usage.
    static func snapshot() -> Snapshot {
        let modelNames = ["deepseek-chat", "deepseek-reasoner", "deepseek-v3.1"]
        let bases: [Int] = [860_000, 240_000, 110_000]
        let rates: [Double] = [0.00000014, 0.00000055, 0.00000028] // ¥/token

        var seed: UInt64 = 0x9E3779B97F4A7C15
        func rnd(_ max: Int) -> Int {
            seed = seed &* 6364136223846793005 &+ 1442695040888963407
            return Int((seed >> 33) % UInt64(max))
        }

        var daysByMonth: [String: [DayUsage]] = [:]
        let today = DayKey.todayKey()

        for i in stride(from: 34, through: 0, by: -1) {
            let key = DayKey.offset(today, by: -i)!
            let weekend = (DayKey.weekday(key) ?? 0) >= 6
            var models: [ModelDayUsage] = []
            for (j, name) in modelNames.enumerated() {
                let base = Double(bases[j]) * (weekend ? 0.55 : 1.0)
                let isToday = i == 0
                let factor = isToday ? (0.35 + Double(rnd(30)) / 100.0)
                                     : (0.55 + Double(rnd(90)) / 100.0)
                let total = Int(base * factor)
                let completion = total / 3 + rnd(4000)
                let prompt = max(total - completion, 0)
                let cost = Double(total) * rates[j]
                models.append(ModelDayUsage(model: name, prompt: prompt,
                                            completion: completion,
                                            cacheHit: prompt / 2, cacheMiss: prompt / 2,
                                            cost: cost))
            }
            let parts = key.split(separator: "-")
            let ym = "\(parts[0])-\(parts[1])"
            daysByMonth[ym, default: []].append(DayUsage(key: key, models: models))
        }

        let months: [MonthUsage] = daysByMonth.map { ym, days in
            let p = ym.split(separator: "-")
            return MonthUsage(year: Int(p[0]) ?? 0, month: Int(p[1]) ?? 0, days: days)
        }.sorted { ($0.year, $0.month) < ($1.year, $1.month) }

        return Snapshot(
            fetchedAt: Date(),
            summary: SummaryData(
                normal: [Wallet(currency: "CNY", balance: 97.53)],
                bonus: [Wallet(currency: "CNY", balance: 10.00)],
                monthlyTokens: 41_380_000,
                monthlyCost: 8.42
            ),
            months: months,
            apiBalance: nil
        )
    }
}
