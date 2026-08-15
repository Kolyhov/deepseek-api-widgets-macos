import SwiftUI

// MARK: - Widget gallery (in-app preview)

struct GalleryView: View {
    @EnvironmentObject var model: AppModel

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            ForEach(WidgetKind.allCases, id: \.self) { kind in
                let family = kind.families.first ?? .systemSmall
                let size = WidgetMetrics.size(for: family)
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 6) {
                        Image(systemName: kind.symbol)
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(Color.dsBlue)
                        Text(L10n.t(kind.titleKey))
                            .font(.system(size: 12, weight: .semibold))
                        Text(L10n.t(kind.descKey))
                            .font(.system(size: 10))
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                        Spacer()
                        Text(sizeLabel(kind))
                            .font(.system(size: 9, weight: .medium))
                            .foregroundStyle(.tertiary)
                    }
                    WidgetRoot(kind: kind,
                               snap: model.snapshot ?? SampleData.snapshot(),
                               familyOverride: kind.families.first)
                        .frame(width: size.width, height: size.height)
                        .background(
                            RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .fill(Color.primary.opacity(0.03))
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .strokeBorder(Color.primary.opacity(0.08), lineWidth: 1)
                        )
                }
            }
        }
    }

    private func sizeLabel(_ kind: WidgetKind) -> String {
        switch kind.families.first {
        case .systemSmall: return "Small · 164×164"
        case .systemMedium: return "Medium · 344×164"
        case .systemLarge: return "Large · 344×344"
        case .systemExtraLarge: return "Extra Large · 704×344"
        default: return ""
        }
    }
}
