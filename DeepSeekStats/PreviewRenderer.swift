import SwiftUI
import AppKit

// MARK: - Offscreen renderer: renders every widget (light + dark)
// Usage: DeepSeekStats --render-preview
// Output: /tmp/deepseek-widget-previews/*.png

enum PreviewRenderer {
    @MainActor
    static func renderAndExit() -> Never {
        func log(_ s: String) {
            FileHandle.standardError.write((s + "\n").data(using: .utf8)!)
        }
        log("render start")
        let dir = "/tmp/deepseek-widget-previews"
        try? FileManager.default.createDirectory(atPath: dir,
                                                 withIntermediateDirectories: true)
        for kind in WidgetKind.allCases {
            for family in kind.families {
                let size = WidgetMetrics.size(for: family)
                for scheme in [ColorScheme.light, ColorScheme.dark] {
                    log("render \(kind.rawValue) \(scheme == .light ? "light" : "dark")...")
                    NSApp.appearance = NSAppearance(named: scheme == .light ? .aqua : .darkAqua)
                    let bg: Color = scheme == .light
                        ? Color(white: 0.96)
                        : Color(red: 0.11, green: 0.11, blue: 0.12)
                    let view = WidgetRoot(kind: kind,
                                          snap: SampleData.snapshot(),
                                          familyOverride: family)
                        .environment(\.colorScheme, scheme)
                        .frame(width: size.width, height: size.height)
                        .background(bg)
                    let renderer = ImageRenderer(content: view)
                    renderer.scale = 2
                    guard let img = renderer.nsImage,
                          let tiff = img.tiffRepresentation,
                          let rep = NSBitmapImageRep(data: tiff),
                          let png = rep.representation(using: .png, properties: [:]) else {
                        log("  FAILED to render \(kind.rawValue)")
                        continue
                    }
                    let name = scheme == .light ? "light" : "dark"
                    let fam = String(describing: family)
                        .replacingOccurrences(of: "system", with: "")
                        .lowercased()
                    let url = URL(fileURLWithPath: "\(dir)/\(kind.rawValue)-\(fam)-\(name).png")
                    try? png.write(to: url)
                    log("  ok \(url.path)")
                }
            }
        }
        log("render done")
        exit(0)
    }
}
