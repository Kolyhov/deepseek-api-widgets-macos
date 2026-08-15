import WidgetKit
import SwiftUI

// MARK: - Widget bundle

@main
struct DeepSeekWidgets: WidgetBundle {
    var body: some Widget {
        BalanceWidget()
        TodayTokensWidget()
        WeekTokensWidget()
        ModelLeaderWidget()
        TodayCostWidget()
        TodayModelsWidget()
        WeekDaysWidget()
        BalanceTodayWidget()
        WeekCostWidget()
        WeekDetailWidget()
        Month30Widget()
        OverviewWidget()
        DashboardWidget()
    }
}

// MARK: - Configurations

struct BalanceWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: WidgetKind.balance.rawValue, provider: Provider(kind: .balance)) { entry in
            WidgetRoot(kind: .balance, snap: entry.snap)
        }
        .configurationDisplayName(L10n.t(.wBalance))
        .description(L10n.t(.wBalanceDesc))
        .supportedFamilies(WidgetKind.balance.families)
    }
}

struct TodayTokensWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: WidgetKind.todayTokens.rawValue, provider: Provider(kind: .todayTokens)) { entry in
            WidgetRoot(kind: .todayTokens, snap: entry.snap)
        }
        .configurationDisplayName(L10n.t(.wToday))
        .description(L10n.t(.wTodayDesc))
        .supportedFamilies(WidgetKind.todayTokens.families)
    }
}

struct WeekTokensWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: WidgetKind.weekTokens.rawValue, provider: Provider(kind: .weekTokens)) { entry in
            WidgetRoot(kind: .weekTokens, snap: entry.snap)
        }
        .configurationDisplayName(L10n.t(.wWeek))
        .description(L10n.t(.wWeekDesc))
        .supportedFamilies(WidgetKind.weekTokens.families)
    }
}

struct ModelLeaderWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: WidgetKind.modelLeader.rawValue, provider: Provider(kind: .modelLeader)) { entry in
            WidgetRoot(kind: .modelLeader, snap: entry.snap)
        }
        .configurationDisplayName(L10n.t(.wLeader))
        .description(L10n.t(.wLeaderDesc))
        .supportedFamilies(WidgetKind.modelLeader.families)
    }
}

struct TodayCostWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: WidgetKind.todayCost.rawValue, provider: Provider(kind: .todayCost)) { entry in
            WidgetRoot(kind: .todayCost, snap: entry.snap)
        }
        .configurationDisplayName(L10n.t(.wCost))
        .description(L10n.t(.wCostDesc))
        .supportedFamilies(WidgetKind.todayCost.families)
    }
}

struct TodayModelsWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: WidgetKind.todayModels.rawValue, provider: Provider(kind: .todayModels)) { entry in
            WidgetRoot(kind: .todayModels, snap: entry.snap)
        }
        .configurationDisplayName(L10n.t(.wTodayModels))
        .description(L10n.t(.wTodayModelsDesc))
        .supportedFamilies(WidgetKind.todayModels.families)
    }
}

struct WeekDaysWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: WidgetKind.weekDays.rawValue, provider: Provider(kind: .weekDays)) { entry in
            WidgetRoot(kind: .weekDays, snap: entry.snap)
        }
        .configurationDisplayName(L10n.t(.wWeekDays))
        .description(L10n.t(.wWeekDaysDesc))
        .supportedFamilies(WidgetKind.weekDays.families)
    }
}

struct BalanceTodayWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: WidgetKind.balanceToday.rawValue, provider: Provider(kind: .balanceToday)) { entry in
            WidgetRoot(kind: .balanceToday, snap: entry.snap)
        }
        .configurationDisplayName(L10n.t(.wBalanceToday))
        .description(L10n.t(.wBalanceTodayDesc))
        .supportedFamilies(WidgetKind.balanceToday.families)
    }
}

struct WeekCostWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: WidgetKind.weekCost.rawValue, provider: Provider(kind: .weekCost)) { entry in
            WidgetRoot(kind: .weekCost, snap: entry.snap)
        }
        .configurationDisplayName(L10n.t(.wWeekCost))
        .description(L10n.t(.wWeekCostDesc))
        .supportedFamilies(WidgetKind.weekCost.families)
    }
}

struct WeekDetailWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: WidgetKind.weekDetail.rawValue, provider: Provider(kind: .weekDetail)) { entry in
            WidgetRoot(kind: .weekDetail, snap: entry.snap)
        }
        .configurationDisplayName(L10n.t(.wWeekDetail))
        .description(L10n.t(.wWeekDetailDesc))
        .supportedFamilies(WidgetKind.weekDetail.families)
    }
}

struct Month30Widget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: WidgetKind.month30.rawValue, provider: Provider(kind: .month30)) { entry in
            WidgetRoot(kind: .month30, snap: entry.snap)
        }
        .configurationDisplayName(L10n.t(.wMonth30))
        .description(L10n.t(.wMonth30Desc))
        .supportedFamilies(WidgetKind.month30.families)
    }
}

struct OverviewWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: WidgetKind.overview.rawValue, provider: Provider(kind: .overview)) { entry in
            WidgetRoot(kind: .overview, snap: entry.snap)
        }
        .configurationDisplayName(L10n.t(.wOverview))
        .description(L10n.t(.wOverviewDesc))
        .supportedFamilies(WidgetKind.overview.families)
    }
}

struct DashboardWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: WidgetKind.dashboard.rawValue, provider: Provider(kind: .dashboard)) { entry in
            WidgetRoot(kind: .dashboard, snap: entry.snap)
        }
        .configurationDisplayName(L10n.t(.wDashboard))
        .description(L10n.t(.wDashboardDesc))
        .supportedFamilies(WidgetKind.dashboard.families)
    }
}
