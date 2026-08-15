import SwiftUI

// MARK: - Settings window

struct SettingsView: View {
    @EnvironmentObject var model: AppModel
    @State private var showTokenHelp = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                header
                accessSection
                refreshSection
                dataSection
                widgetsSection
                gallerySection
            }
            .padding(22)
        }
        .frame(minWidth: 760, minHeight: 700)
        .sheet(isPresented: $showTokenHelp) { TokenHelpSheet() }
    }

    private var header: some View {
        HStack(spacing: 10) {
            Image(systemName: "waveform")
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(Color.dsBlue)
            VStack(alignment: .leading, spacing: 2) {
                Text(L10n.t(.appName))
                    .font(.system(size: 18, weight: .bold))
                Text("macOS widgets for DeepSeek API usage")
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
    }

    private func sectionTitle(_ key: L10n.Key) -> some View {
        Text(L10n.t(key))
            .font(.system(size: 12, weight: .semibold))
            .foregroundStyle(.secondary)
            .tracking(0.4)
    }

    private var accessSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionTitle(.sectionAccess)
            VStack(alignment: .leading, spacing: 10) {
                TextField(L10n.t(.tokenField), text: $model.token)
                    .textFieldStyle(.roundedBorder)
                    .font(.system(size: 11, design: .monospaced))
                    .lineLimit(1)
                Button(L10n.t(.tokenHelp)) { showTokenHelp = true }
                    .font(.system(size: 11))
                TextField(L10n.t(.apiKeyField), text: $model.apiKey)
                    .textFieldStyle(.roundedBorder)
                    .font(.system(size: 11, design: .monospaced))
                Text(L10n.t(.apiKeyHelp))
                    .font(.system(size: 10))
                    .foregroundStyle(.secondary)
                HStack(spacing: 10) {
                    Button(L10n.t(.save)) { model.saveAuth() }
                    Button(L10n.t(.test)) {
                        Task { await model.refresh(force: true) }
                    }
                    Spacer()
                    statusView
                }
            }
            .card()
        }
    }

    @ViewBuilder
    private var statusView: some View {
        if let ok = model.statusOK {
            Label(model.statusText ?? "", systemImage: ok ? "checkmark.circle.fill" : "xmark.circle.fill")
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(ok ? Color.green : Color.red)
                .help(model.errorDetail ?? "")
        } else if let text = model.statusText {
            Text(text)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(.secondary)
        }
    }

    private var refreshSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionTitle(.sectionRefresh)
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 14) {
                    Text(L10n.t(.interval))
                        .font(.system(size: 12))
                    Picker("", selection: $model.interval) {
                        ForEach([5, 10, 15, 30, 60], id: \.self) { m in
                            Text("\(m)").tag(m)
                        }
                    }
                    .labelsHidden()
                    .frame(width: 90)
                    Spacer()
                    Button(L10n.t(.refreshNow)) {
                        Task { await model.refresh(force: true) }
                    }
                }
                if let s = model.snapshot {
                    Text("\(L10n.t(.lastFetch)): \(Fmt.updated(s.fetchedAt))")
                        .font(.system(size: 10))
                        .foregroundStyle(.secondary)
                }
            }
            .card()
        }
    }

    private var dataSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionTitle(.sectionData)
            VStack(alignment: .leading, spacing: 8) {
                Toggle(isOn: Binding(
                    get: { model.isDemo },
                    set: { model.setDemo($0) }
                )) {
                    Text(L10n.t(.demo))
                        .font(.system(size: 12, weight: .medium))
                }
                Text(L10n.t(.demoHelp))
                    .font(.system(size: 10))
                    .foregroundStyle(.secondary)
            }
            .card()
        }
    }

    private var widgetsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionTitle(.sectionWidgets)
            VStack(alignment: .leading, spacing: 10) {
                Text(L10n.t(.widgetsHelp))
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
                Link(destination: URL(string: "https://platform.deepseek.com/usage")!) {
                    Label(L10n.t(.openUsage), systemImage: "arrow.up.right.square")
                        .font(.system(size: 11, weight: .medium))
                }
            }
            .card()
        }
    }

    private var gallerySection: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionTitle(.sectionGallery)
            GalleryView()
        }
    }
}

// MARK: - Token help sheet

struct TokenHelpSheet: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(L10n.t(.tokenHelp))
                .font(.system(size: 14, weight: .bold))
            Text(L10n.t(.howToGetToken))
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
            HStack {
                Spacer()
                Button("OK") { dismiss() }
                    .keyboardShortcut(.defaultAction)
            }
        }
        .padding(22)
        .frame(width: 380)
    }
}
