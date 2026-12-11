import AppKit
import Foundation

guard CommandLine.arguments.count == 2 else {
    fputs("usage: generate-icon.swift <AppIcon.iconset>\n", stderr)
    exit(2)
}

let outputDirectory = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
let variants: [(name: String, pixels: Int)] = [
    ("icon_16x16.png", 16),
    ("icon_16x16@2x.png", 32),
    ("icon_32x32.png", 32),
    ("icon_32x32@2x.png", 64),
    ("icon_128x128.png", 128),
    ("icon_128x128@2x.png", 256),
    ("icon_256x256.png", 256),
    ("icon_256x256@2x.png", 512),
    ("icon_512x512.png", 512),
    ("icon_512x512@2x.png", 1024)
]

func drawIcon(pixels: Int) -> Data {
    guard let bitmap = NSBitmapImageRep(
        bitmapDataPlanes: nil,
        pixelsWide: pixels,
        pixelsHigh: pixels,
        bitsPerSample: 8,
        samplesPerPixel: 4,
        hasAlpha: true,
        isPlanar: false,
        colorSpaceName: .deviceRGB,
        bytesPerRow: 0,
        bitsPerPixel: 0
    ) else {
        fatalError("Could not allocate icon bitmap")
    }

    let size = CGFloat(pixels)
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bitmap)

    let background = NSBezierPath(
        roundedRect: NSRect(x: size * 0.06, y: size * 0.06, width: size * 0.88, height: size * 0.88),
        xRadius: size * 0.22,
        yRadius: size * 0.22
    )
    NSColor(calibratedRed: 0.08, green: 0.32, blue: 0.72, alpha: 1).setFill()
    background.fill()

    let cursor = NSBezierPath()
    cursor.move(to: NSPoint(x: size * 0.31, y: size * 0.78))
    cursor.line(to: NSPoint(x: size * 0.31, y: size * 0.24))
    cursor.line(to: NSPoint(x: size * 0.44, y: size * 0.37))
    cursor.line(to: NSPoint(x: size * 0.53, y: size * 0.20))
    cursor.line(to: NSPoint(x: size * 0.63, y: size * 0.25))
    cursor.line(to: NSPoint(x: size * 0.54, y: size * 0.42))
    cursor.line(to: NSPoint(x: size * 0.71, y: size * 0.42))
    cursor.close()
    NSColor.white.setFill()
    cursor.fill()

    NSGraphicsContext.current?.flushGraphics()
    NSGraphicsContext.restoreGraphicsState()

    guard let data = bitmap.representation(using: .png, properties: [:]) else {
        fatalError("Could not encode icon PNG")
    }
    return data
}

try FileManager.default.createDirectory(
    at: outputDirectory,
    withIntermediateDirectories: true
)

for variant in variants {
    try drawIcon(pixels: variant.pixels).write(
        to: outputDirectory.appendingPathComponent(variant.name)
    )
}
