// Draws the MDMAc icon (a two-tone capsule: Markdown "M↓" + Mac "⌘") into an .iconset folder.
// Usage: swift scripts/make-icon.swift <out.iconset>
import AppKit

let out = URL(fileURLWithPath: CommandLine.arguments[1])
try FileManager.default.createDirectory(at: out, withIntermediateDirectories: true)

func rgb(_ hex: Int, _ alpha: CGFloat = 1) -> NSColor {
    NSColor(srgbRed: CGFloat(hex >> 16 & 0xFF) / 255, green: CGFloat(hex >> 8 & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255, alpha: alpha)
}

/// Draws `text` centred on `center`, using the glyphs' visual bounds.
func drawCentered(_ text: String, size: CGFloat, weight: NSFont.Weight, color: NSColor, at center: NSPoint) {
    let str = NSAttributedString(string: text, attributes: [
        .font: NSFont.systemFont(ofSize: size, weight: weight), .foregroundColor: color])
    let bounds = str.boundingRect(with: .zero, options: [.usesDeviceMetrics])
    str.draw(at: NSPoint(x: center.x - bounds.midX, y: center.y - bounds.midY))
}

func png(_ px: Int) -> Data {
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: px, pixelsHigh: px, bitsPerSample: 8,
                               samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                               colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)

    // Work in a 200×200 design space; the tile (10…190) maps onto the macOS 824 px grid of a 1024 canvas.
    let space = NSAffineTransform()
    space.scale(by: CGFloat(px) / 1024)
    space.translateX(by: 100, yBy: 100)
    space.scale(by: 824 / 180)
    space.translateX(by: -10, yBy: -10)
    space.concat()

    // Tile
    rgb(0xF1EFE8).setFill()
    NSBezierPath(roundedRect: NSRect(x: 10, y: 10, width: 180, height: 180), xRadius: 40.4, yRadius: 40.4).fill()

    // Capsule, centred and tilted 35° (rising to the right)
    let capsule = NSAffineTransform()
    capsule.translateX(by: 100, yBy: 100)
    capsule.rotate(byDegrees: 35)
    capsule.concat()

    let shadow = NSShadow()
    shadow.shadowOffset = NSSize(width: 0, height: -3)
    shadow.shadowBlurRadius = 6
    shadow.shadowColor = rgb(0x000000, 0.22)

    func half(_ side: CGFloat) -> NSBezierPath {  // side: -1 left, +1 right
        let p = NSBezierPath()
        p.move(to: NSPoint(x: 0, y: -34))
        p.line(to: NSPoint(x: 38 * side, y: -34))
        p.appendArc(withCenter: NSPoint(x: 38 * side, y: 0), radius: 34,
                    startAngle: 270, endAngle: 90, clockwise: side < 0)
        p.line(to: NSPoint(x: 0, y: 34))
        p.close()
        return p
    }

    NSGraphicsContext.saveGraphicsState()
    shadow.set()
    rgb(0x534AB7).setFill(); half(-1).fill()
    rgb(0xEF9F27).setFill(); half(1).fill()
    NSGraphicsContext.restoreGraphicsState()

    // Gloss on the left half
    let gloss = NSBezierPath()
    gloss.move(to: NSPoint(x: -44, y: 22))
    gloss.line(to: NSPoint(x: -4, y: 22))
    gloss.lineWidth = 5
    gloss.lineCapStyle = .round
    rgb(0x7F77DD, 0.7).setStroke()
    gloss.stroke()

    drawCentered("M↓", size: 28, weight: .heavy, color: rgb(0xEEEDFE), at: NSPoint(x: -30, y: -2))
    drawCentered("⌘", size: 34, weight: .bold, color: rgb(0x412402), at: NSPoint(x: 30, y: 0))

    NSGraphicsContext.restoreGraphicsState()
    return rep.representation(using: .png, properties: [:])!
}

for pt in [16, 32, 128, 256, 512] {
    try png(pt).write(to: out.appendingPathComponent("icon_\(pt)x\(pt).png"))
    try png(pt * 2).write(to: out.appendingPathComponent("icon_\(pt)x\(pt)@2x.png"))
}
