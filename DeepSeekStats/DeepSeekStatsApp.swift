import SwiftUI
import AppKit

// MARK: - App entry

@main
struct DeepSeekStatsApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var model = AppModel()

    var body: some Scene {
        WindowGroup(id: "main") {
            SettingsView()
                .environmentObject(model)
        }
        .defaultSize(width: 780, height: 720)
        .windowResizability(.contentMinSize)

        MenuBarExtra {
            MenuBarView()
                .environmentObject(model)
        } label: {
            Image(systemName: "waveform")
        }
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        if CommandLine.arguments.contains("--render-preview") {
            PreviewRenderer.renderAndExit()
        }
    }
}
