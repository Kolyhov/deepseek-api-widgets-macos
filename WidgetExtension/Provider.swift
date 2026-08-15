import WidgetKit
import SwiftUI

// MARK: - Timeline provider

struct SnapEntry: TimelineEntry {
    let date: Date
    let snap: Snapshot?
}

struct Provider: TimelineProvider {
    let kind: WidgetKind

    private func syncLang() {
        // The sandboxed extension must not read system preferences
        // (cfprefsd deadlock with ad-hoc signing); the language is
        // carried over from the host app in the shared state file.
        if let lang = SnapshotStore.shared.lang {
            L10n.forcedLang = lang
        }
    }

    func placeholder(in context: Context) -> SnapEntry {
        syncLang()
        // Show the real snapshot immediately when available; fall back to
        // sample data only so the widget never looks broken before the
        // first timeline arrives.
        let s = SnapshotStore.shared.snapshot ?? SampleData.snapshot()
        return SnapEntry(date: .now, snap: s)
    }

    func getSnapshot(in context: Context, completion: @escaping (SnapEntry) -> Void) {
        syncLang()
        let s = SnapshotStore.shared.snapshot
            ?? (context.isPreview ? SampleData.snapshot() : nil)
        completion(SnapEntry(date: .now, snap: s))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<SnapEntry>) -> Void) {
        syncLang()
        let store = SnapshotStore.shared
        Task {
            await store.refreshIfStale()
            let entry = SnapEntry(date: .now, snap: store.snapshot)
            let next = Date().addingTimeInterval(15 * 60)
            await MainActor.run {
                completion(Timeline(entries: [entry], policy: .after(next)))
            }
        }
    }
}
