import Foundation

// MARK: - Formatting helpers (locale-aware)

enum Fmt {
    static var lang: Lang { L10n.current }
    static var locale: Locale { lang.locale }

    // ── tokens: 123 → "123", 12345 → "12.3K", 1_234_567 → "1.2M" ──
    static func tokens(_ n: Int) -> String {
        if n < 1000 { return "\(n)" }
        let units: [(limit: Double, suffix: String)] = [
            (1_000_000_000, "B"), (1_000_000, "M"), (1_000, "K")
        ]
        for u in units where Double(n) >= u.limit {
            let v = Double(n) / u.limit
            return trim(String(format: "%.1f", v)) + u.suffix
        }
        return "\(n)"
    }

    // ── money: 110.0 → "¥110", 0.01234 → "¥0.0123" ──
    static func money(_ v: Double, currency: String) -> String {
        let sym = symbol(currency)
        if v == 0 { return sym + "0" }
        let digits = v >= 100 ? 2 : (v >= 1 ? 3 : 4)
        return sym + trim(String(format: "%.\(digits)f", v))
    }

    static func symbol(_ code: String) -> String {
        switch code.uppercased() {
        case "CNY": return "¥"
        case "USD": return "$"
        case "EUR": return "€"
        case "GBP": return "£"
        case "JPY": return "¥"
        case "RUB": return "₽"
        default: return code
        }
    }

    /// Percentage change; nil when the base is zero.
    static func pctChange(new: Double, old: Double) -> Double? {
        guard old > 0 else { return nil }
        return (new - old) / old * 100
    }

    static func pctString(_ pct: Double) -> String {
        let v = abs(pct)
        let s: String
        if v >= 10 { s = String(format: "%.0f", v) }
        else if v >= 1 { s = String(format: "%.1f", v) }
        else { s = String(format: "%.1f", v) }
        return s.replacingOccurrences(of: ".", with: lang.decimalSeparator)
    }

    // ── relative "5 min ago" / "5 минут назад" ──
    static func updated(_ date: Date, reference: Date = Date()) -> String {
        let interval = reference.timeIntervalSince(date)
        if interval < 60 { return L10n.t(.justNow) }
        let f = RelativeDateTimeFormatter()
        f.locale = locale
        f.unitsStyle = .short
        return f.localizedString(for: date, relativeTo: reference)
    }

    // ── short time "12:34" ──
    static func shortTime(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = locale
        f.dateFormat = "HH:mm"
        return f.string(from: date)
    }

    // ── weekday short label: "Пн", "Mon", "周一" ──
    static func weekdayShort(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = locale
        f.dateFormat = "E"
        return f.string(from: date)
    }

    static func weekdayShort(_ key: String) -> String {
        guard let d = DayKey.date(key) else { return "" }
        return weekdayShort(d)
    }

    // ── "12:34" or "5 мин назад" for footers ──
    static func footerTime(_ date: Date) -> String {
        shortTime(date)
    }

    private static func trim(_ s: String) -> String {
        var r = s
        if r.contains(".") || r.contains(",") {
            while r.hasSuffix("0") { r.removeLast() }
            if r.hasSuffix(".") || r.hasSuffix(",") { r.removeLast() }
        }
        return r
    }
}
