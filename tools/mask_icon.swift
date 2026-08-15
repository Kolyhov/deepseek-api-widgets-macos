import AppKit

// Masks a source image into a 1024×1024 macOS-style icon:
// rounded-rect with transparent corners. Usage:
//   mask_icon <source-image> <output-dir>
// Writes <output-dir>/icon_1024.png

guard CommandLine.arguments.count > 2 else {
    FileHandle.standardError.write("usage: mask_icon <src> <outdir>\n".data(using: .utf8)!)
    exit(1)
}
let srcPath = CommandLine.arguments[1]
let outDir = CommandLine.arguments[2]

guard let img = NSImage(contentsOfFile: srcPath) else {
    FileHandle.standardError.write("cannot load \(srcPath)\n".data(using: .utf8)!)
    exit(1)
}

let size = 1024
let cornerRadius: CGFloat = 185 // ≈ 18% — standard macOS icon curvature

guard let rep = NSBitmapImageRep(
    bitmapDataPlanes: nil, pixelsWide: size, pixelsHigh: size,
    bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
    colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0
) else { exit(1) }

NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
NSGraphicsContext.current?.imageInterpolation = .high
NSGraphicsContext.current?.shouldAntialias = true

let rect = NSRect(x: 0, y: 0, width: size, height: size)
let path = NSBezierPath(roundedRect: rect, xRadius: cornerRadius, yRadius: cornerRadius)
path.addClip()
img.draw(in: rect, from: .zero, operation: .copy, fraction: 1.0)
NSGraphicsContext.restoreGraphicsState()

guard let png = rep.representation(using: .png, properties: [:]) else { exit(1) }
try? FileManager.default.createDirectory(atPath: outDir, withIntermediateDirectories: true)
let outURL = URL(fileURLWithPath: outDir).appendingPathComponent("icon_1024.png")
try? png.write(to: outURL)
print("wrote \(outURL.path)")
