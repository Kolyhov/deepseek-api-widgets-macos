import SwiftUI
import WidgetKit

// MARK: - Design system
// Minimalist, DeepSeek-inspired: white/gray translucent cards on glass,
// brand blue #4D6BFE accent, rounded typography for numbers.
// Everything adapts to the system light/dark appearance automatically.

extension Color {
    static let dsBlue = Color(red: 0.302, green: 0.420, blue: 1.000) // #4D6BFE
}

enum ModelStyle {
    static let palette: [Color] = [
        Color(red: 0.302, green: 0.420, blue: 1.000), // DeepSeek blue
        Color(red: 0.000, green: 0.690, blue: 0.694), // teal
        Color(red: 0.690, green: 0.440, blue: 0.960), // purple
        Color(red: 1.000, green: 0.580, blue: 0.200), // orange
        Color(red: 0.980, green: 0.420, blue: 0.600), // pink
        Color(red: 0.300, green: 0.760, blue: 0.430), // green
        Color(red: 0.560, green: 0.600, blue: 0.660)  // gray
    ]

    static func color(for model: String) -> Color {
        var h: UInt64 = 5381
        for b in model.utf8 { h = (h &* 33) &+ UInt64(b) }
        return palette[Int(h % UInt64(palette.count))]
    }

    static func displayName(_ raw: String) -> String {
        WidgetKindInfo.displayName(raw)
    }
}

extension View {
    func card(radius: CGFloat = 12) -> some View {
        self
            .padding(10)
            .background(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(Color.primary.opacity(0.05))
            )
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .strokeBorder(Color.primary.opacity(0.07), lineWidth: 1)
            )
    }
}

// MARK: - Shared components

struct WHeader: View {
    var symbol: String? = nil
    var text: String
    var trailing: String? = nil

    var body: some View {
        HStack(spacing: 4) {
            if let symbol {
                Image(systemName: symbol)
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(Color.dsBlue)
            }
            Text(text)
                .font(.system(size: 11, weight: .semibold))
                .tracking(0.3)
                .foregroundStyle(.secondary)
                .lineLimit(1)
            Spacer(minLength: 4)
            if let trailing {
                Text(trailing)
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                    .lineLimit(1)
            }
        }
    }
}

struct BigNumber: View {
    var text: String
    var size: CGFloat = 30

    init(_ text: String, size: CGFloat = 30) {
        self.text = text
        self.size = size
    }

    var body: some View {
        Text(text)
            .font(.system(size: size, weight: .semibold, design: .rounded))
            .monospacedDigit()
            .lineLimit(1)
            .minimumScaleFactor(0.45)
    }
}

struct DeltaChip: View {
    var pct: Double?
    var label: String

    var body: some View {
        HStack(spacing: 3) {
            if let p = pct {
                Image(systemName: p >= 0 ? "arrow.up.right" : "arrow.down.right")
                    .font(.system(size: 8, weight: .bold))
                Text("\(Fmt.pctString(p))%")
                    .font(.system(size: 10, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                Text(label)
                    .font(.system(size: 10, weight: .regular))
                    .foregroundStyle(.tertiary)
            } else {
                Text("—")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(.tertiary)
            }
        }
        .foregroundStyle(pct.map { $0 >= 0 ? Color.orange : Color.green } ?? Color.secondary)
    }
}

struct ModelBarRow: View {
    var model: String
    var tokens: Int
    var fraction: Double
    var barWidth: CGFloat = 48
    var showCost: Bool = false
    var cost: Double = 0
    var currency: String = "CNY"
    var showShare: Bool = false
    var share: Double = 0

    var body: some View {
        HStack(spacing: 7) {
            Circle()
                .fill(ModelStyle.color(for: model))
                .frame(width: 6, height: 6)
            Text(ModelStyle.displayName(model))
                .font(.system(size: 11, weight: .medium))
                .lineLimit(1)
            Spacer(minLength: 4)
            GeometryReader { g in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.primary.opacity(0.08))
                    Capsule()
                        .fill(ModelStyle.color(for: model))
                        .frame(width: max(2, g.size.width * min(max(fraction, 0), 1)))
                }
            }
            .frame(width: barWidth, height: 5)
            Text(Fmt.tokens(tokens))
                .font(.system(size: 11, weight: .semibold, design: .rounded))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.5)
            if showShare {
                Text("\(Int(share * 100))%")
                    .font(.system(size: 9, weight: .medium, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(.tertiary)
                    .frame(width: 26, alignment: .trailing)
                    .lineLimit(1)
            }
            if showCost {
                Text(Fmt.money(cost, currency: currency))
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(.secondary)
                    .frame(width: 50, alignment: .trailing)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
            }
        }
    }
}

struct MiniBars: View {
    struct Item {
        var value: Double
        var label: String?
        var isToday: Bool
    }

    var items: [Item]
    var format: (Double) -> String
    var barHeight: CGFloat = 56
    var spacing: CGFloat = 4

    var body: some View {
        let maxV = max(items.map { $0.value }.max() ?? 0, 0.0001)
        VStack(spacing: 3) {
            HStack(alignment: .bottom, spacing: spacing) {
                ForEach(items.indices, id: \.self) { i in
                    Text(items[i].isToday ? format(items[i].value) : " ")
                        .font(.system(size: 9, weight: .semibold, design: .rounded))
                        .foregroundStyle(Color.dsBlue)
                        .monospacedDigit()
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                        .frame(maxWidth: .infinity)
                }
            }
            .frame(height: 11)
            HStack(alignment: .bottom, spacing: spacing) {
                ForEach(items.indices, id: \.self) { i in
                    RoundedRectangle(cornerRadius: 3, style: .continuous)
                        .fill(items[i].isToday ? Color.dsBlue : Color.primary.opacity(0.14))
                        .frame(height: max(3, barHeight * items[i].value / maxV))
                        .frame(maxWidth: .infinity)
                }
            }
            .frame(height: barHeight, alignment: .bottom)
            HStack(alignment: .top, spacing: spacing) {
                ForEach(items.indices, id: \.self) { i in
                    Text(items[i].label ?? " ")
                        .font(.system(size: 9, weight: items[i].isToday ? .semibold : .medium))
                        .foregroundStyle(items[i].isToday ? Color.dsBlue : Color.secondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                        .frame(maxWidth: .infinity)
                }
            }
            .frame(height: 12)
        }
    }
}

struct Sparkline: View {
    var values: [Double]
    var color: Color = .dsBlue

    var body: some View {
        GeometryReader { g in
            let maxV = values.max() ?? 0
            let minV = values.min() ?? 0
            let span = maxV - minV
            let flat = span == 0 && values.count > 0
            let pts: [CGPoint] = values.enumerated().map { i, v in
                let x = values.count > 1
                    ? g.size.width * CGFloat(i) / CGFloat(values.count - 1)
                    : g.size.width / 2
                let y = flat
                    ? g.size.height / 2
                    : g.size.height - g.size.height * CGFloat((v - minV) / max(span, 0.0001))
                return CGPoint(x: x, y: y)
            }
            ZStack {
                if pts.count > 1 {
                    Path { p in
                        p.move(to: CGPoint(x: pts[0].x, y: g.size.height))
                        p.addLine(to: pts[0])
                        for pt in pts.dropFirst() { p.addLine(to: pt) }
                        p.addLine(to: CGPoint(x: pts[pts.count - 1].x, y: g.size.height))
                        p.closeSubpath()
                    }
                    .fill(
                        LinearGradient(colors: [color.opacity(0.18), color.opacity(0.0)],
                                       startPoint: .top, endPoint: .bottom)
                    )
                    Path { p in
                        p.move(to: pts[0])
                        for pt in pts.dropFirst() { p.addLine(to: pt) }
                    }
                    .stroke(color, style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round))
                } else {
                    Rectangle().fill(color.opacity(0.15))
                }
            }
        }
    }
}

struct ShareRing: View {
    var fraction: Double
    var color: Color

    var body: some View {
        ZStack {
            Circle().stroke(Color.primary.opacity(0.1), lineWidth: 7)
            Circle()
                .trim(from: 0, to: min(max(fraction, 0), 1))
                .stroke(color, style: StrokeStyle(lineWidth: 7, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
    }
}

struct MiniCard: View {
    var symbol: String
    var label: String
    var value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack(spacing: 4) {
                Image(systemName: symbol)
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundStyle(.secondary)
                Text(label)
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Text(value)
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.5)
        }
        .padding(8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(Color.primary.opacity(0.05))
        )
    }
}

struct FooterTime: View {
    let snap: Snapshot

    var body: some View {
        HStack(spacing: 3) {
            Image(systemName: "clock")
            Text(Fmt.footerTime(snap.fetchedAt))
        }
        .font(.system(size: 9, weight: .medium))
        .foregroundStyle(.tertiary)
    }
}

// MARK: - Sizes

enum WidgetMetrics {
    // macOS 26 actual widget sizes (from system placeholder cache):
    // small 164×164, medium 344×164, large 344×344,
    // extra large is LANDSCAPE 704×344.
    static func size(for family: WidgetFamily) -> CGSize {
        switch family {
        case .systemSmall: return CGSize(width: 164, height: 164)
        case .systemMedium: return CGSize(width: 344, height: 164)
        case .systemLarge: return CGSize(width: 344, height: 344)
        case .systemExtraLarge: return CGSize(width: 704, height: 344)
        default: return CGSize(width: 164, height: 164)
        }
    }
}

// MARK: - Widget kind

enum WidgetKind: String, CaseIterable {
    case balance, todayTokens, weekTokens, modelLeader, todayCost
    case todayModels, weekDays, balanceToday, weekCost
    case weekDetail, month30, overview, dashboard

    var families: [WidgetFamily] {
        switch self {
        case .balance, .todayTokens, .weekTokens, .todayCost:
            return [.systemSmall]
        case .modelLeader:
            return [.systemSmall, .systemMedium]
        case .todayModels, .weekDays, .balanceToday, .weekCost:
            return [.systemMedium]
        case .weekDetail, .month30, .overview:
            return [.systemLarge]
        case .dashboard:
            return [.systemExtraLarge]
        }
    }

    var symbol: String {
        switch self {
        case .balance: return "creditcard.fill"
        case .todayTokens: return "bolt.fill"
        case .weekTokens: return "chart.bar.xaxis"
        case .modelLeader: return "trophy.fill"
        case .todayCost: return "sum"
        case .todayModels: return "square.stack.3d.up.fill"
        case .weekDays: return "calendar"
        case .balanceToday: return "rectangle.split.2x1.fill"
        case .weekCost: return "yensign.circle.fill"
        case .weekDetail: return "tablecells.fill"
        case .month30: return "chart.bar.fill"
        case .overview: return "speedometer"
        case .dashboard: return "square.grid.2x2.fill"
        }
    }

    var titleKey: L10n.Key {
        switch self {
        case .balance: return .wBalance
        case .todayTokens: return .wToday
        case .weekTokens: return .wWeek
        case .modelLeader: return .wLeader
        case .todayCost: return .wCost
        case .todayModels: return .wTodayModels
        case .weekDays: return .wWeekDays
        case .balanceToday: return .wBalanceToday
        case .weekCost: return .wWeekCost
        case .weekDetail: return .wWeekDetail
        case .month30: return .wMonth30
        case .overview: return .wOverview
        case .dashboard: return .wDashboard
        }
    }

    var descKey: L10n.Key {
        switch self {
        case .balance: return .wBalanceDesc
        case .todayTokens: return .wTodayDesc
        case .weekTokens: return .wWeekDesc
        case .modelLeader: return .wLeaderDesc
        case .todayCost: return .wCostDesc
        case .todayModels: return .wTodayModelsDesc
        case .weekDays: return .wWeekDaysDesc
        case .balanceToday: return .wBalanceTodayDesc
        case .weekCost: return .wWeekCostDesc
        case .weekDetail: return .wWeekDetailDesc
        case .month30: return .wMonth30Desc
        case .overview: return .wOverviewDesc
        case .dashboard: return .wDashboardDesc
        }
    }
}

// MARK: - Root

struct WidgetRoot: View {
    let kind: WidgetKind
    let snap: Snapshot?

    /// Used by the in-app gallery to render a specific size;
    /// in a real widget the system provides the family.
    var familyOverride: WidgetFamily? = nil

    @Environment(\.widgetFamily) private var widgetFamily

    var body: some View {
        Group {
            if let snap {
                content(snap)
            } else {
                ConfigView(kind: kind)
            }
        }
        .widgetURL(URL(string: "deepseekstats://open"))
        .containerBackground(for: .widget) {
            Rectangle().fill(.regularMaterial)
        }
    }

    private var effectiveFamily: WidgetFamily { familyOverride ?? widgetFamily }

    @ViewBuilder
    private func content(_ s: Snapshot) -> some View {
        switch kind {
        case .balance: BalanceView(snap: s)
        case .todayTokens: TodayTokensView(snap: s)
        case .weekTokens: WeekTokensView(snap: s)
        case .modelLeader:
            if effectiveFamily == .systemMedium {
                ModelLeaderMediumView(snap: s)
            } else {
                ModelLeaderSmallView(snap: s)
            }
        case .todayCost: TodayCostView(snap: s)
        case .todayModels: TodayModelsView(snap: s)
        case .weekDays: WeekDaysView(snap: s)
        case .balanceToday: BalanceTodayView(snap: s)
        case .weekCost: WeekCostView(snap: s)
        case .weekDetail: WeekDetailView(snap: s)
        case .month30: Month30View(snap: s)
        case .overview: OverviewView(snap: s)
        case .dashboard: DashboardView(snap: s)
        }
    }
}

struct ConfigView: View {
    let kind: WidgetKind

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: kind.symbol)
                .font(.system(size: 24, weight: .medium))
                .foregroundStyle(Color.dsBlue)
            Text(L10n.t(.configure))
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
