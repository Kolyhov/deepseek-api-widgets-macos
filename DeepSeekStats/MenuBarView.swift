import SwiftUI
import AppKit

// MARK: - Menu bar extra

struct MenuBarView: View {
    @EnvironmentObject var model: AppModel
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(L10n.t(.appName))
                    .font(.system(size: 13, weight: .bold))
                Spacer()
                if let s = model.snapshot {
                    Text(Fmt.updated(s.fetchedAt))
                        .font(.system(size: 10))
                        .foregroundStyle(.tertiary)
                }
            }
            if let s = model.snapshot {
                MenuRow(symbol: "creditcard.fill",
                        label: L10n.t(.balance),
                        value: Fmt.money(s.mainBalance, currency: s.mainCurrency))
                MenuRow(symbol: "bolt.fill",
                        label: L10n.t(.today),
                        value: "\(Fmt.tokens(s.today?.totalTokens ?? 0)) · \(Fmt.money(s.today?.totalCost ?? 0, currency: s.mainCurrency))")
                let week = s.totals(s.weekDays())
                MenuRow(symbol: "chart.bar.xaxis",
                        label: L10n.t(.week),
                        value: "\(Fmt.tokens(week.tokens)) · \(Fmt.money(week.cost, currency: s.mainCurrency))")
            } else {
                Text(L10n.t(.statusNoAuth))
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
            }
            Divider()
            Button {
                Task { await model.refresh(force: true) }
            } label: {
                Label(L10n.t(.refreshNow), systemImage: "arrow.clockwise")
            }
            Button {
                openWindow(id: "main")
            } label: {
                Label(L10n.t(.settings), systemImage: "gearshape")
            }
            Toggle(isOn: Binding(
                get: { model.isDemo },
                set: { model.setDemo($0) }
            )) {
                Label(L10n.t(.demo), systemImage: "sparkles")
                    .font(.system(size: 12))
            }
            Divider()
            Button {
                NSApp.terminate(nil)
            } label: {
                Label(L10n.t(.quit), systemImage: "power")
            }
        }
        .padding(12)
        .frame(width: 270)
    }
}

private struct MenuRow: View {
    var symbol: String
    var label: String
    var value: String

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: symbol)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(.secondary)
                .frame(width: 16)
            Text(label)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .monospacedDigit()
        }
    }
}
