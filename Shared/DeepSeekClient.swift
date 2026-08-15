import Foundation

// MARK: - DeepSeek client
// Official API:      GET https://api.deepseek.com/user/balance   (API key)
// Platform internal: GET https://platform.deepseek.com/api/v0/... (userToken)

enum ClientError: LocalizedError {
    case http(Int)
    case biz(String?)
    case parse

    var errorDescription: String? {
        switch self {
        case .http(let code): return "HTTP \(code)"
        case .biz(let msg): return msg ?? "API error"
        case .parse: return "parse error"
        }
    }
}

struct DeepSeekClient {
    static let base = URL(string: "https://platform.deepseek.com/api/v0")!
    static let apiBase = URL(string: "https://api.deepseek.com")!

    private static let headers: [String: String] = [
        "x-app-version": "1.0.0",
        "Origin": "https://platform.deepseek.com",
        "Referer": "https://platform.deepseek.com/usage",
        "User-Agent": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0.0.0 Safari/537.36",
        "Accept": "application/json, text/plain, */*"
    ]

    /// The user pastes either the raw token or the JSON from localStorage;
    /// extract the real bearer token from either form.
    static func extractToken(_ raw: String) -> String {
        let t = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        if let data = t.data(using: .utf8),
           let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
           let v = obj["value"] as? String {
            return v.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        return t
    }

    // ── low level ──────────────────────────────────────────────
    private static func get(_ url: URL, token: String? = nil, apiKey: String? = nil) async throws -> [String: Any] {
        var req = URLRequest(url: url)
        req.timeoutInterval = 25
        for (k, v) in headers { req.setValue(v, forHTTPHeaderField: k) }
        if let t = token { req.setValue("Bearer \(t)", forHTTPHeaderField: "Authorization") }
        if let k = apiKey { req.setValue("Bearer \(k)", forHTTPHeaderField: "Authorization") }
        let (data, resp) = try await URLSession.shared.data(for: req)
        if let http = resp as? HTTPURLResponse, !(200..<300).contains(http.statusCode) {
            throw ClientError.http(http.statusCode)
        }
        guard let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw ClientError.parse
        }
        return obj
    }

    private static func bizData(_ root: [String: Any]) throws -> Any {
        guard let code = root["code"] as? Int, code == 0 else {
            throw ClientError.biz(root["msg"] as? String ?? root["message"] as? String)
        }
        guard let data = root["data"] as? [String: Any] else { throw ClientError.parse }
        guard let bizCode = data["biz_code"] as? Int, bizCode == 0 else {
            throw ClientError.biz(data["biz_msg"] as? String)
        }
        return data["biz_data"] as Any
    }

    private static func double(_ v: Any?) -> Double {
        guard let v else { return 0 }
        if let d = v as? Double { return d }
        if let n = v as? NSNumber { return n.doubleValue }
        if let s = v as? String { return Double(s) ?? 0 }
        return 0
    }

    private static func int(_ v: Any?) -> Int { Int(double(v)) }

    // ── summary: wallets + monthly totals ──────────────────────
    static func summary(token: String) async throws -> SummaryData {
        let root = try await get(base.appendingPathComponent("users/get_user_summary"), token: token)
        let biz = (try? bizData(root)) as? [String: Any] ?? root

        func wallets(_ key: String) -> [Wallet] {
            (biz[key] as? [[String: Any]])?.compactMap { w in
                guard w["balance"] != nil else { return nil }
                return Wallet(currency: w["currency"] as? String ?? "CNY",
                              balance: double(w["balance"]))
            } ?? []
        }
        let costs = (biz["monthly_costs"] as? [[String: Any]]) ?? []
        let monthlyCost = costs.first.map { double($0["amount"]) } ?? 0
        return SummaryData(
            normal: wallets("normal_wallets"),
            bonus: wallets("bonus_wallets"),
            monthlyTokens: int(biz["monthly_token_usage"]),
            monthlyCost: monthlyCost
        )
    }

    // ── usage/amount: tokens per model per day ─────────────────
    static func monthUsage(year: Int, month: Int, token: String) async throws -> [DayUsage] {
        var comps = URLComponents(url: base.appendingPathComponent("usage/amount"), resolvingAgainstBaseURL: false)!
        comps.queryItems = [
            URLQueryItem(name: "month", value: "\(month)"),
            URLQueryItem(name: "year", value: "\(year)")
        ]
        let root = try await get(comps.url!, token: token)
        let biz = (try? bizData(root)) as? [String: Any] ?? root
        let days = (biz["days"] as? [[String: Any]]) ?? []
        var result: [DayUsage] = []
        for d in days {
            guard let key = d["date"] as? String else { continue }
            var models: [ModelDayUsage] = []
            for me in (d["data"] as? [[String: Any]]) ?? [] {
                let name = me["model"] as? String ?? "unknown"
                var prompt = 0, completion = 0, cacheHit = 0, cacheMiss = 0
                for u in (me["usage"] as? [[String: Any]]) ?? [] {
                    let type = u["type"] as? String ?? ""
                    let amt = int(u["amount"])
                    switch type {
                    case "RESPONSE_TOKEN": completion += amt
                    case "PROMPT_CACHE_HIT_TOKEN": prompt += amt; cacheHit += amt
                    case "PROMPT_CACHE_MISS_TOKEN": prompt += amt; cacheMiss += amt
                    case "PROMPT_TOKEN": prompt += amt
                    default: break
                    }
                }
                models.append(ModelDayUsage(model: name, prompt: prompt,
                                            completion: completion,
                                            cacheHit: cacheHit, cacheMiss: cacheMiss,
                                            cost: 0))
            }
            result.append(DayUsage(key: key, models: models))
        }
        return result
    }

    // ── usage/cost: cost per model per day ─────────────────────
    static func monthCost(year: Int, month: Int, token: String) async throws -> [String: [String: Double]] {
        var comps = URLComponents(url: base.appendingPathComponent("usage/cost"), resolvingAgainstBaseURL: false)!
        comps.queryItems = [
            URLQueryItem(name: "month", value: "\(month)"),
            URLQueryItem(name: "year", value: "\(year)")
        ]
        let root = try await get(comps.url!, token: token)
        let biz = try bizData(root)
        let container: [String: Any] = (biz as? [String: Any])
            ?? ((biz as? [[String: Any]])?.first)
            ?? [:]
        var out: [String: [String: Double]] = [:]
        for d in (container["days"] as? [[String: Any]]) ?? [] {
            guard let key = d["date"] as? String else { continue }
            var mm: [String: Double] = [:]
            for me in (d["data"] as? [[String: Any]]) ?? [] {
                let name = me["model"] as? String ?? "unknown"
                let total = (me["usage"] as? [[String: Any]])?.reduce(0.0) { acc, u in
                    acc + double(u["amount"])
                } ?? 0
                mm[name, default: 0] += total
            }
            out[key] = mm
        }
        return out
    }

    // ── official balance endpoint (API key) ────────────────────
    static func apiBalance(apiKey: String) async throws -> [Wallet] {
        let root = try await get(apiBase.appendingPathComponent("user/balance"), apiKey: apiKey)
        guard let ok = root["is_available"] as? Bool, ok else {
            throw ClientError.biz(root["error"] as? String)
        }
        let infos = (root["balance_infos"] as? [[String: Any]]) ?? []
        return infos.compactMap { i in
            guard i["total_balance"] != nil else { return nil }
            return Wallet(currency: i["currency"] as? String ?? "CNY",
                          balance: double(i["total_balance"]))
        }
    }

    // ── month windows needed to cover the last 35 days ─────────
    static func requiredMonths() -> [(year: Int, month: Int)] {
        var seen = Set<String>()
        var result: [(year: Int, month: Int)] = []
        for i in 0..<35 {
            guard let k = DayKey.offset(DayKey.todayKey(), by: -i) else { continue }
            let parts = k.split(separator: "-")
            guard parts.count == 3 else { continue }
            let ym = "\(parts[0])-\(parts[1])"
            if !seen.contains(ym) {
                seen.insert(ym)
                result.append((Int(parts[0]) ?? 0, Int(parts[1]) ?? 0))
            }
        }
        return result
    }

    // ── merge usage + cost into DayUsage list ──────────────────
    static func merge(usage: [DayUsage], cost: [String: [String: Double]]) -> [DayUsage] {
        usage.map { day in
            var models = day.models
            if let cm = cost[day.key] {
                for i in models.indices {
                    models[i].cost = cm[models[i].model] ?? 0
                }
                for (name, c) in cm where !models.contains(where: { $0.model == name }) {
                    models.append(ModelDayUsage(model: name, prompt: 0, completion: 0,
                                                cacheHit: 0, cacheMiss: 0, cost: c))
                }
            }
            return DayUsage(key: day.key, models: models)
        }
    }
}
