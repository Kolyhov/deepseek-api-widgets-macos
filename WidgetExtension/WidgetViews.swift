import SwiftUI

// MARK: - Small widgets

struct BalanceView: View {
    let snap: Snapshot

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            WHeader(symbol: "creditcard.fill", text: L10n.t(.dsBalance))
            Spacer(minLength: 2)
            BigNumber(Fmt.money(snap.mainBalance, currency: snap.mainCurrency), size: 30)
            if snap.bonusBalance > 0 {
                Text("\(Fmt.money(snap.bonusBalance, currency: snap.mainCurrency)) · \(L10n.t(.bonus))")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 2)
            FooterTime(snap: snap)
        }
        .padding(14)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }
}

struct TodayTokensView: View {
    let snap: Snapshot

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            WHeader(symbol: "bolt.fill", text: L10n.t(.today))
            Spacer(minLength: 2)
            let today = snap.today
            let yesterday = snap.day(DayKey.daysAgoKey(1))
            BigNumber(Fmt.tokens(today?.totalTokens ?? 0), size: 32)
            DeltaChip(
                pct: Fmt.pctChange(new: Double(today?.totalTokens ?? 0),
                                   old: Double(yesterday?.totalTokens ?? 0)),
                label: L10n.t(.vsYesterday)
            )
            Spacer(minLength: 2)
            if let top = today?.models.max(by: { $0.total < $1.total }) {
                HStack(spacing: 5) {
                    Circle()
                        .fill(ModelStyle.color(for: top.model))
                        .frame(width: 6, height: 6)
                    Text(ModelStyle.displayName(top.model))
                        .font(.system(size: 10, weight: .medium))
                        .lineLimit(1)
                    Spacer(minLength: 0)
                    Text(Fmt.tokens(top.total))
                        .font(.system(size: 10, weight: .semibold, design: .rounded))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            } else {
                Text(L10n.t(.noData))
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }
}

struct WeekTokensView: View {
    let snap: Snapshot

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            WHeader(symbol: "chart.bar.xaxis", text: L10n.t(.week))
            Spacer(minLength: 2)
            let week = snap.weekDays()
            let tot = snap.totals(week)
            let prev = snap.totals(snap.weekDays(ending: DayKey.daysAgoKey(7)))
            BigNumber(Fmt.tokens(tot.tokens), size: 28)
            HStack(spacing: 6) {
                Text("≈ \(Fmt.money(tot.cost, currency: snap.mainCurrency))")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                DeltaChip(
                    pct: Fmt.pctChange(new: Double(tot.tokens), old: Double(prev.tokens)),
                    label: L10n.t(.vsPrevWeek)
                )
            }
            Spacer(minLength: 2)
            Sparkline(values: week.map { Double($0.day?.totalTokens ?? 0) }, color: .dsBlue)
                .frame(height: 22)
        }
        .padding(14)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }
}

struct TodayCostView: View {
    let snap: Snapshot

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            WHeader(symbol: "sum", text: L10n.t(.spending))
            Spacer(minLength: 2)
            BigNumber(Fmt.money(snap.today?.totalCost ?? 0, currency: snap.mainCurrency), size: 27)
            Text("\(L10n.t(.last7)): \(Fmt.money(snap.totals(snap.weekDays()).cost, currency: snap.mainCurrency))")
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(.secondary)
                .lineLimit(1)
            Spacer(minLength: 2)
            HStack(spacing: 4) {
                Text(L10n.t(.dsBalanceShort))
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(.tertiary)
                    .lineLimit(1)
                Spacer(minLength: 4)
                Text(Fmt.money(snap.mainBalance, currency: snap.mainCurrency))
                    .font(.system(size: 10, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                    .lineLimit(1)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }
}

// MARK: - Medium widgets

struct ModelLeaderMediumView: View {
    let snap: Snapshot

    var body: some View {
        HStack(spacing: 10) {
            // Left square: today's totals
            VStack(alignment: .leading, spacing: 4) {
                WHeader(symbol: "bolt.fill", text: L10n.t(.today))
                Spacer(minLength: 0)
                BigNumber(Fmt.tokens(snap.today?.totalTokens ?? 0), size: 26)
                Text("≈ \(Fmt.money(snap.today?.totalCost ?? 0, currency: snap.mainCurrency))")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                Spacer(minLength: 0)
                let yesterday = snap.day(DayKey.daysAgoKey(1))
                DeltaChip(
                    pct: Fmt.pctChange(new: Double(snap.today?.totalTokens ?? 0),
                                       old: Double(yesterday?.totalTokens ?? 0)),
                    label: L10n.t(.vsYesterday)
                )
            }
            .card()
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            // Right square: today's leader
            VStack(alignment: .leading, spacing: 4) {
                WHeader(symbol: "trophy.fill", text: L10n.t(.leaderToday))
                Spacer(minLength: 0)
                let models = (snap.today?.models ?? []).sorted { $0.total > $1.total }.filter { $0.total > 0 }
                if let top = models.first {
                    let total = max(snap.today?.totalTokens ?? 1, 1)
                    HStack(spacing: 8) {
                        ZStack {
                            ShareRing(fraction: Double(top.total) / Double(total),
                                      color: ModelStyle.color(for: top.model))
                            Text("\(Int(Double(top.total) / Double(total) * 100))%")
                                .font(.system(size: 11, weight: .bold, design: .rounded))
                                .monospacedDigit()
                        }
                        .frame(width: 44, height: 44)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(ModelStyle.displayName(top.model))
                                .font(.system(size: 12, weight: .semibold))
                                .lineLimit(1)
                            Text(Fmt.tokens(top.total))
                                .font(.system(size: 10, weight: .medium, design: .rounded))
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }
                        Spacer(minLength: 0)
                    }
                } else {
                    Text(L10n.t(.noData))
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(.tertiary)
                }
                Spacer(minLength: 0)
                if models.count > 1 {
                    Text("2. \(ModelStyle.displayName(models[1].model)) · \(Fmt.tokens(models[1].total))")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(.tertiary)
                        .lineLimit(1)
                } else if !models.isEmpty {
                    Text(L10n.tf(.amongModels, models.count))
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(.tertiary)
                        .lineLimit(1)
                }
            }
            .card()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .padding(12)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}


struct ModelLeaderSmallView: View {
    let snap: Snapshot

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            WHeader(symbol: "trophy.fill", text: L10n.t(.leaderToday))
            Spacer(minLength: 2)
            let models = (snap.today?.models ?? []).sorted { $0.total > $1.total }.filter { $0.total > 0 }
            if let top = models.first {
                let share = Double(top.total) / Double(max(snap.today?.totalTokens ?? 1, 1))
                HStack(spacing: 6) {
                    Circle()
                        .fill(ModelStyle.color(for: top.model))
                        .frame(width: 6, height: 6)
                    Text(ModelStyle.displayName(top.model))
                        .font(.system(size: 13, weight: .semibold))
                        .lineLimit(1)
                    Spacer(minLength: 4)
                    Text("\(Int(share * 100))%")
                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                Text(Fmt.tokens(top.total))
                    .font(.system(size: 26, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
            } else {
                Text(L10n.t(.noData))
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(.tertiary)
            }
            Spacer(minLength: 2)
            if models.count > 1 {
                Text("2. \(ModelStyle.displayName(models[1].model)) · \(Fmt.tokens(models[1].total))")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(.tertiary)
                    .lineLimit(1)
            } else if !models.isEmpty {
                Text(L10n.tf(.amongModels, models.count))
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(.tertiary)
                    .lineLimit(1)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }
}

struct TodayModelsView: View {
    let snap: Snapshot

    var body: some View {
        VStack(spacing: 3) {
            let todayTotal = snap.today?.totalTokens ?? 0
            WHeader(symbol: "square.stack.3d.up.fill",
                    text: L10n.t(.todayByModels),
                    trailing: Fmt.tokens(todayTotal))
            let models = (snap.today?.models ?? []).sorted { $0.total > $1.total }.filter { $0.total > 0 }
            if models.isEmpty {
                Spacer(minLength: 0)
                Text(L10n.t(.noData))
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.tertiary)
                Spacer(minLength: 0)
            } else {
                let maxT = models.first?.total ?? 1
                ForEach(models.prefix(5), id: \.model) { m in
                    ModelBarRow(model: m.model,
                                tokens: m.total,
                                fraction: Double(m.total) / Double(max(1, maxT)),
                                barWidth: 46,
                                showShare: true,
                                share: Double(m.total) / Double(max(1, todayTotal)))
                }
                Spacer(minLength: 0)
                Rectangle()
                    .fill(Color.primary.opacity(0.08))
                    .frame(height: 1)
                HStack(spacing: 4) {
                    Text(L10n.t(.todayCost))
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                    Spacer(minLength: 4)
                    Text(Fmt.money(snap.today?.totalCost ?? 0, currency: snap.mainCurrency))
                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                        .monospacedDigit()
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                }
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }
}

struct WeekDaysView: View {
    let snap: Snapshot

    var body: some View {
        VStack(spacing: 8) {
            let week = snap.weekDays()
            let tot = snap.totals(week)
            WHeader(symbol: "calendar",
                    text: L10n.t(.weekDaysTitle),
                    trailing: Fmt.tokens(tot.tokens))
            MiniBars(
                items: week.map {
                    MiniBars.Item(value: Double($0.day?.totalTokens ?? 0),
                                  label: Fmt.weekdayShort($0.key),
                                  isToday: $0.key == DayKey.todayKey())
                },
                format: { Fmt.tokens(Int($0)) },
                barHeight: 52
            )
            HStack {
                Text("\(L10n.t(.perDay)) ≈ \(Fmt.tokens(tot.tokens / 7))")
                    .lineLimit(1)
                Spacer(minLength: 4)
                Text("\(L10n.t(.yesterday)): \(Fmt.tokens(snap.day(DayKey.daysAgoKey(1))?.totalTokens ?? 0))")
                    .lineLimit(1)
            }
            .font(.system(size: 10, weight: .medium))
            .foregroundStyle(.secondary)
        }
        .padding(14)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }
}

struct BalanceTodayView: View {
    let snap: Snapshot

    var body: some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 4) {
                WHeader(symbol: "creditcard.fill", text: L10n.t(.dsBalance))
                Spacer(minLength: 0)
                BigNumber(Fmt.money(snap.mainBalance, currency: snap.mainCurrency), size: 23)
                Text("\(L10n.t(.bonus)) \(Fmt.money(snap.bonusBalance, currency: snap.mainCurrency))")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                Spacer(minLength: 0)
            }
            .card()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            VStack(alignment: .leading, spacing: 4) {
                WHeader(symbol: "bolt.fill", text: L10n.t(.today))
                Spacer(minLength: 0)
                BigNumber(Fmt.tokens(snap.today?.totalTokens ?? 0), size: 23)
                Text("≈ \(Fmt.money(snap.today?.totalCost ?? 0, currency: snap.mainCurrency))")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                Spacer(minLength: 0)
            }
            .card()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .padding(12)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct WeekCostView: View {
    let snap: Snapshot

    var body: some View {
        VStack(spacing: 8) {
            let week = snap.weekDays()
            let tot = snap.totals(week)
            WHeader(symbol: "yensign.circle.fill",
                    text: L10n.t(.weekCostTitle),
                    trailing: Fmt.money(tot.cost, currency: snap.mainCurrency))
            MiniBars(
                items: week.map {
                    MiniBars.Item(value: $0.day?.totalCost ?? 0,
                                  label: Fmt.weekdayShort($0.key),
                                  isToday: $0.key == DayKey.todayKey())
                },
                format: { Fmt.money($0, currency: snap.mainCurrency) },
                barHeight: 52
            )
            let top = snap.perModel(week).prefix(3)
            HStack(spacing: 10) {
                ForEach(Array(top), id: \.model) { m in
                    HStack(spacing: 4) {
                        Circle()
                            .fill(ModelStyle.color(for: m.model))
                            .frame(width: 5, height: 5)
                        Text(ModelStyle.displayName(m.model))
                            .lineLimit(1)
                        Text(Fmt.money(m.cost, currency: snap.mainCurrency))
                            .font(.system(size: 10, weight: .semibold, design: .rounded))
                            .lineLimit(1)
                    }
                    .font(.system(size: 9, weight: .medium))
                    .foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }
}

// MARK: - Large widgets

struct WeekDetailView: View {
    let snap: Snapshot

    private func spark(_ model: String, _ week: [(key: String, day: DayUsage?)]) -> [Double] {
        week.map { Double($0.day?.model(model)?.total ?? 0) }
    }

    var body: some View {
        VStack(spacing: 6) {
            let week = snap.weekDays()
            let tot = snap.totals(week)
            let agg = snap.perModel(week).filter { $0.tokens > 0 }
            WHeader(symbol: "tablecells.fill",
                    text: L10n.t(.weekByModels),
                    trailing: Fmt.tokens(tot.tokens))
            if agg.isEmpty {
                Spacer(minLength: 0)
                Text(L10n.t(.noData))
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.tertiary)
                Spacer(minLength: 0)
            } else {
                ForEach(agg.prefix(6), id: \.model) { m in
                    HStack(spacing: 8) {
                        Circle()
                            .fill(ModelStyle.color(for: m.model))
                            .frame(width: 6, height: 6)
                        Text(ModelStyle.displayName(m.model))
                            .font(.system(size: 11, weight: .medium))
                            .lineLimit(1)
                            .frame(width: 92, alignment: .leading)
                        Sparkline(values: spark(m.model, week), color: ModelStyle.color(for: m.model))
                            .frame(width: 52, height: 20)
                        Spacer(minLength: 0)
                        Text(Fmt.tokens(m.tokens))
                            .font(.system(size: 11, weight: .semibold, design: .rounded))
                            .monospacedDigit()
                            .lineLimit(1)
                            .minimumScaleFactor(0.5)
                        Text(Fmt.money(m.cost, currency: snap.mainCurrency))
                            .font(.system(size: 10, weight: .medium))
                            .foregroundStyle(.secondary)
                            .frame(width: 50, alignment: .trailing)
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)
                    }
                }
                Rectangle()
                    .fill(Color.primary.opacity(0.08))
                    .frame(height: 1)
                HStack {
                    Text(L10n.t(.total))
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(.secondary)
                    Spacer(minLength: 0)
                    Text(Fmt.tokens(tot.tokens))
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                    Text(Fmt.money(tot.cost, currency: snap.mainCurrency))
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(.secondary)
                        .frame(width: 56, alignment: .trailing)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                }
                Spacer(minLength: 8)
                MiniBars(
                    items: week.map {
                        MiniBars.Item(value: Double($0.day?.totalTokens ?? 0),
                                      label: Fmt.weekdayShort($0.key),
                                      isToday: $0.key == DayKey.todayKey())
                    },
                    format: { Fmt.tokens(Int($0)) },
                    barHeight: 46
                )
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }
}

struct Month30View: View {
    let snap: Snapshot

    var body: some View {
        VStack(spacing: 8) {
            let m30 = snap.last30()
            let tot = snap.totals(m30)
            WHeader(symbol: "chart.bar.fill",
                    text: L10n.t(.last30),
                    trailing: Fmt.tokens(tot.tokens))
            MiniBars(
                items: m30.enumerated().map { i, item in
                    MiniBars.Item(
                        value: Double(item.day?.totalTokens ?? 0),
                        label: (i == 0 || i == m30.count - 1 || item.key == DayKey.todayKey())
                            ? String(DayKey.dayOfMonth(item.key) ?? 0)
                            : nil,
                        isToday: item.key == DayKey.todayKey()
                    )
                },
                format: { Fmt.tokens(Int($0)) },
                barHeight: 148,
                spacing: 2
            )
            HStack(spacing: 8) {
                Text("\(L10n.t(.perDay)) ≈ \(Fmt.tokens(tot.tokens / 30))")
                    .lineLimit(1)
                Spacer(minLength: 4)
                Text("≈ \(Fmt.money(tot.cost, currency: snap.mainCurrency))")
                    .lineLimit(1)
            }
            .font(.system(size: 10, weight: .medium))
            .foregroundStyle(.secondary)
            Rectangle()
                .fill(Color.primary.opacity(0.08))
                .frame(height: 1)
            let top = snap.perModel(m30).filter { $0.tokens > 0 }.prefix(3)
            if top.isEmpty {
                Spacer(minLength: 0)
                Text(L10n.t(.noData))
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.tertiary)
                Spacer(minLength: 0)
            } else {
                ForEach(Array(top), id: \.model) { m in
                    ModelBarRow(model: m.model,
                                tokens: m.tokens,
                                fraction: Double(m.tokens) / Double(max(1, top.first?.tokens ?? 1)),
                                barWidth: 44,
                                showCost: true,
                                cost: m.cost,
                                currency: snap.mainCurrency)
                }
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }
}

struct OverviewView: View {
    let snap: Snapshot

    var body: some View {
        VStack(spacing: 10) {
            let week = snap.weekDays()
            let tot = snap.totals(week)
            HStack(spacing: 10) {
                MiniCard(symbol: "creditcard.fill",
                         label: L10n.t(.dsBalanceShort),
                         value: Fmt.money(snap.mainBalance, currency: snap.mainCurrency))
                MiniCard(symbol: "bolt.fill",
                         label: L10n.t(.today),
                         value: Fmt.tokens(snap.today?.totalTokens ?? 0))
                MiniCard(symbol: "chart.bar.xaxis",
                         label: L10n.t(.week),
                         value: Fmt.tokens(tot.tokens))
            }
            MiniBars(
                items: week.map {
                    MiniBars.Item(value: Double($0.day?.totalTokens ?? 0),
                                  label: Fmt.weekdayShort($0.key),
                                  isToday: $0.key == DayKey.todayKey())
                },
                format: { Fmt.tokens(Int($0)) },
                barHeight: 78
            )
            WHeader(symbol: "square.stack.3d.up.fill",
                    text: L10n.t(.models),
                    trailing: L10n.t(.last7))
            let top = snap.perModel(week).filter { $0.tokens > 0 }.prefix(4)
            if top.isEmpty {
                Spacer(minLength: 0)
                Text(L10n.t(.noData))
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.tertiary)
                Spacer(minLength: 0)
            } else {
                ForEach(Array(top), id: \.model) { m in
                    ModelBarRow(model: m.model,
                                tokens: m.tokens,
                                fraction: Double(m.tokens) / Double(max(1, top.first?.tokens ?? 1)),
                                barWidth: 52,
                                showCost: true,
                                cost: m.cost,
                                currency: snap.mainCurrency)
                }
                Rectangle()
                    .fill(Color.primary.opacity(0.08))
                    .frame(height: 1)
                HStack {
                    Text(L10n.t(.total))
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(.secondary)
                    Spacer(minLength: 0)
                    Text(Fmt.tokens(tot.tokens))
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                    Text(Fmt.money(tot.cost, currency: snap.mainCurrency))
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(.secondary)
                        .frame(width: 56, alignment: .trailing)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                }
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }
}

// MARK: - Extra large widget (macOS 26: landscape 704×344)

struct DashboardView: View {
    let snap: Snapshot

    var body: some View {
        VStack(spacing: 10) {
            HStack {
                HStack(spacing: 6) {
                    Image(systemName: "waveform")
                        .foregroundStyle(Color.dsBlue)
                    Text(L10n.t(.appName))
                        .font(.system(size: 13, weight: .bold))
                }
                Spacer(minLength: 0)
                Label(Fmt.updated(snap.fetchedAt), systemImage: "clock")
                    .font(.system(size: 9, weight: .medium))
                    .foregroundStyle(.tertiary)
                    .lineLimit(1)
            }
            let week = snap.weekDays()
            let weekTot = snap.totals(week)
            let m30 = snap.last30()
            let m30Tot = snap.totals(m30)
            HStack(alignment: .top, spacing: 8) {
                // Column 1: 2×2 metric cards
                VStack(spacing: 8) {
                    HStack(spacing: 8) {
                        MiniCard(symbol: "creditcard.fill",
                                 label: L10n.t(.dsBalanceShort),
                                 value: Fmt.money(snap.mainBalance, currency: snap.mainCurrency))
                        MiniCard(symbol: "bolt.fill",
                                 label: L10n.t(.today),
                                 value: Fmt.tokens(snap.today?.totalTokens ?? 0))
                    }
                    HStack(spacing: 8) {
                        MiniCard(symbol: "chart.bar.xaxis",
                                 label: L10n.t(.week),
                                 value: Fmt.tokens(weekTot.tokens))
                        MiniCard(symbol: "calendar",
                                 label: L10n.t(.month),
                                 value: Fmt.tokens(snap.summary?.monthlyTokens ?? m30Tot.tokens))
                    }
                }
                .frame(width: 196)
                // Column 2: week bars
                VStack(alignment: .leading, spacing: 6) {
                    WHeader(symbol: "calendar",
                            text: L10n.t(.weekDaysTitle),
                            trailing: Fmt.tokens(weekTot.tokens))
                    MiniBars(
                        items: week.map {
                            MiniBars.Item(value: Double($0.day?.totalTokens ?? 0),
                                          label: Fmt.weekdayShort($0.key),
                                          isToday: $0.key == DayKey.todayKey())
                        },
                        format: { Fmt.tokens(Int($0)) },
                        barHeight: 48
                    )
                    Spacer(minLength: 0)
                }
                .card()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                // Column 3: today by model
                VStack(alignment: .leading, spacing: 4) {
                    WHeader(symbol: "square.stack.3d.up.fill",
                            text: L10n.t(.todayByModels),
                            trailing: Fmt.tokens(snap.today?.totalTokens ?? 0))
                    let todayTotal = snap.today?.totalTokens ?? 0
                    let models = (snap.today?.models ?? []).sorted { $0.total > $1.total }.filter { $0.total > 0 }
                    if models.isEmpty {
                        Spacer(minLength: 0)
                        Text(L10n.t(.noData))
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(.tertiary)
                        Spacer(minLength: 0)
                    } else {
                        let maxT = models.first?.total ?? 1
                        ForEach(models.prefix(3), id: \.model) { m in
                            ModelBarRow(model: m.model,
                                        tokens: m.total,
                                        fraction: Double(m.total) / Double(max(1, maxT)),
                                        barWidth: 32,
                                        showShare: true,
                                        share: Double(m.total) / Double(max(1, todayTotal)))
                        }
                        Spacer(minLength: 0)
                    }
                }
                .card()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            HStack(alignment: .top, spacing: 8) {
                // Bottom left: 30 days
                VStack(alignment: .leading, spacing: 6) {
                    WHeader(symbol: "chart.bar.fill",
                            text: L10n.t(.last30),
                            trailing: Fmt.tokens(m30Tot.tokens))
                    MiniBars(
                        items: m30.enumerated().map { i, item in
                            MiniBars.Item(
                                value: Double(item.day?.totalTokens ?? 0),
                                label: (i == 0 || i == m30.count - 1 || item.key == DayKey.todayKey())
                                    ? String(DayKey.dayOfMonth(item.key) ?? 0)
                                    : nil,
                                isToday: item.key == DayKey.todayKey()
                            )
                        },
                        format: { Fmt.tokens(Int($0)) },
                        barHeight: 44,
                        spacing: 2
                    )
                    HStack(spacing: 6) {
                        Text("\(L10n.t(.perDay)) ≈ \(Fmt.tokens(m30Tot.tokens / 30))")
                            .lineLimit(1)
                        Spacer(minLength: 4)
                        Text("≈ \(Fmt.money(m30Tot.cost, currency: snap.mainCurrency))")
                            .lineLimit(1)
                    }
                    .font(.system(size: 9, weight: .medium))
                    .foregroundStyle(.secondary)
                    Spacer(minLength: 0)
                }
                .card()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                // Bottom right: top models, last 7 days
                VStack(alignment: .leading, spacing: 4) {
                    WHeader(symbol: "tablecells.fill",
                            text: L10n.t(.models),
                            trailing: L10n.t(.last7))
                    let top = snap.perModel(week).filter { $0.tokens > 0 }.prefix(4)
                    if top.isEmpty {
                        Spacer(minLength: 0)
                        Text(L10n.t(.noData))
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(.tertiary)
                        Spacer(minLength: 0)
                    } else {
                        ForEach(Array(top), id: \.model) { m in
                            ModelBarRow(model: m.model,
                                        tokens: m.tokens,
                                        fraction: Double(m.tokens) / Double(max(1, top.first?.tokens ?? 1)),
                                        barWidth: 34,
                                        showCost: true,
                                        cost: m.cost,
                                        currency: snap.mainCurrency)
                        }
                        Spacer(minLength: 0)
                    }
                }
                .card()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            Spacer(minLength: 0)
        }
        .padding(12)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }
}
