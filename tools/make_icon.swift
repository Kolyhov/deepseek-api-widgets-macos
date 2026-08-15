import AppKit

// Renders a 1024×1024 app icon: DeepSeek-blue rounded square with a white waveform.

let canvas = NSSize(width: 1024, height: 1024)
let image = NSImage(size: canvas)
image.lockFocus()

let rect = NSRect(origin: .zero, size: canvas)
NSColor(calibratedRed: 0.302, green: 0.420, blue: 1.0, alpha: 1).setFill()
NSBezierPath(roundedRect: rect, xRadius: 224, yRadius: 224).fill()

let heights: [CGFloat] = [0.38, 0.72, 0.95, 0.60, 0.28, 0.52, 0.85, 0.42]
let barW: CGFloat = 58
let gap: CGFloat = 36
let totalW = CGFloat(heights.count) * barW + CGFloat(heights.count - 1) * gap
var x = (1024 - totalW) / 2
NSColor.white.withAlphaComponent(0.97).setFill()
for h in heights {
    let barH = h * 560
    let y = (1024 - barH) / 2
    NSBezierPath(roundedRect: NSRect(x: x, y: y, width: barW, height: barH),
                 xRadius: barW / 2, yRadius: barW / 2).fill()
    x += barW + gap
}

image.unlockFocus()

guard let tiff = image.tiffRepresentation,
      let rep = NSBitmapImageRep(data: tiff),
      let png = rep.representation(using: .png, properties: [:]) else {
    exit(1)
}
let outDir = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "."
try? FileManager.default.createDirectory(atPath: outDir, withIntermediateDirectories: true)
try? png.write(to: URL(fileURLWithPath: "\(outDir)/icon_1024.png"))
exit(0)
