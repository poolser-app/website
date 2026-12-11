// Renders assets/social-preview.png (1200x630) from the pinned brand art and a native capture.
// Usage, from the repository root: swift scripts/social-preview.swift
import AppKit

let size = NSSize(width: 1200, height: 630)
let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
func image(_ path: String) -> NSImage {
    guard let image = NSImage(contentsOf: root.appendingPathComponent(path)) else { fatalError("Missing \(path)") }
    return image
}
func color(_ hex: UInt32, _ alpha: CGFloat = 1) -> NSColor {
    NSColor(srgbRed: CGFloat(hex >> 16 & 0xFF) / 255, green: CGFloat(hex >> 8 & 0xFF) / 255, blue: CGFloat(hex & 0xFF) / 255, alpha: alpha)
}

let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(size.width), pixelsHigh: Int(size.height), bitsPerSample: 8,
                           samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
// Layout below is written top-down; AppKit's origin is bottom-left.
func r(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat) -> NSRect { NSRect(x: x, y: size.height - y - h, width: w, height: h) }

// Canvas and Soft Crest (same outline as the pages: M1 0H.75C.57 0 .54 .89 .39 .82C.14 .53 .11 .98 0 .96V0Z).
color(0xF5F7F3).setFill(); NSRect(origin: .zero, size: size).fill()
let crestW: CGFloat = 1200, crestH: CGFloat = 200
func p(_ x: CGFloat, _ y: CGFloat) -> NSPoint { NSPoint(x: x * crestW, y: size.height - y * crestH) }
let crest = NSBezierPath()
crest.move(to: p(1, 0)); crest.line(to: p(0.75, 0))
crest.curve(to: p(0.39, 0.82), controlPoint1: p(0.57, 0), controlPoint2: p(0.54, 0.89))
crest.curve(to: p(0, 0.96), controlPoint1: p(0.14, 0.53), controlPoint2: p(0.11, 0.98))
crest.line(to: p(0, 0)); crest.close()
NSGradient(colors: [color(0x2E82F0), color(0x30B8A6), color(0x59CC6B)], atLocations: [0, 0.34, 0.7], colorSpace: .sRGB)!.draw(in: crest, angle: 0)
NSGradient(colors: [color(0xFFFFFF, 0.3), color(0xFFFFFF, 0)], atLocations: [0, 0.5], colorSpace: .sRGB)!.draw(in: crest, angle: -90)
image("assets/eyes.webp").draw(in: r(64, 30, 120, 71))

// Native popover capture on the right, cropped to its summary and first card.
let shot = image("screenshots/mac-popover-light.webp")
let card = r(730, 110, 410, 560)
NSGraphicsContext.saveGraphicsState()
let shadow = NSShadow(); shadow.shadowColor = color(0x153D47, 0.16); shadow.shadowBlurRadius = 30; shadow.shadowOffset = NSSize(width: 0, height: -10); shadow.set()
color(0xFFFFFF).setFill(); NSBezierPath(roundedRect: card, xRadius: 22, yRadius: 22).fill()
NSGraphicsContext.restoreGraphicsState()
NSGraphicsContext.saveGraphicsState()
NSBezierPath(roundedRect: card, xRadius: 22, yRadius: 22).addClip()
let scale = card.width / shot.size.width
let drawn = shot.size.height * scale
shot.draw(in: NSRect(x: card.minX, y: card.maxY - drawn, width: card.width, height: drawn))
NSGraphicsContext.restoreGraphicsState()
color(0xDCE7E5).setStroke(); let outline = NSBezierPath(roundedRect: card, xRadius: 22, yRadius: 22); outline.lineWidth = 1.5; outline.stroke()

// Logo, wordmark and established product copy.
image("assets/logo-128.webp").draw(in: r(72, 250, 88, 88))
func text(_ string: String, _ font: NSFont, _ ink: NSColor, _ origin: NSPoint, width: CGFloat = 600, height: CGFloat = 120) {
    let style = NSMutableParagraphStyle(); style.lineHeightMultiple = 1.05
    NSAttributedString(string: string, attributes: [.font: font, .foregroundColor: ink, .paragraphStyle: style])
        .draw(with: r(origin.x, origin.y, width, height), options: [.usesLineFragmentOrigin, .truncatesLastVisibleLine])
}
let demi = NSFont(name: "AvenirNext-DemiBold", size: 76) ?? .boldSystemFont(ofSize: 76)
let medium = NSFont(name: "AvenirNext-Medium", size: 34) ?? .systemFont(ofSize: 34)
text("Poolser", demi, color(0x153D47), NSPoint(x: 176, y: 238))
text("Uniswap fees, always in view", medium, color(0x153D47), NSPoint(x: 74, y: 372))
text("Uniswap v3 and v4 positions in your Mac menu bar", NSFont(name: "AvenirNext-Regular", size: 26) ?? .systemFont(ofSize: 26), color(0x536D76), NSPoint(x: 74, y: 424), width: 640)

NSGraphicsContext.current = nil
let out = root.appendingPathComponent("assets/social-preview.png")
try! rep.representation(using: .png, properties: [:])!.write(to: out)
print("Wrote \(out.path)")
