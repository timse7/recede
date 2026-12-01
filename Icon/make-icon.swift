// Renders the Recede app icon: a sharp front window, with the windows
// behind it receding towards a vanishing point. Usage: swift make-icon.swift <out.png> [size]
import AppKit

let args = CommandLine.arguments
let out = args.count > 1 ? args[1] : "icon_1024.png"
let S = CGFloat(args.count > 2 ? Double(args[2])! : 1024)
let k = S / 1024 // design is on a 1024 grid

let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(S), pixelsHigh: Int(S),
                           bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                           colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
let cg = NSGraphicsContext.current!.cgContext
cg.scaleBy(x: k, y: k)

func rgb(_ r: Int, _ g: Int, _ b: Int, _ a: CGFloat = 1) -> NSColor {
    NSColor(srgbRed: CGFloat(r) / 255, green: CGFloat(g) / 255, blue: CGFloat(b) / 255, alpha: a)
}

// Body: 824x824 squircle centred on the 1024 canvas (Apple's macOS icon grid).
let body = NSRect(x: 100, y: 100, width: 824, height: 824)
let squircle = NSBezierPath(roundedRect: body, xRadius: 185, yRadius: 185)

NSGraphicsContext.saveGraphicsState()
let shadow = NSShadow()
shadow.shadowColor = .black.withAlphaComponent(0.35)
shadow.shadowBlurRadius = 24
shadow.shadowOffset = NSSize(width: 0, height: -10)
shadow.set()
rgb(40, 30, 90).setFill()
squircle.fill()
NSGraphicsContext.restoreGraphicsState()

NSGraphicsContext.saveGraphicsState()
squircle.addClip()
NSGradient(colors: [rgb(124, 77, 255), rgb(64, 40, 170), rgb(28, 22, 82)],
           atLocations: [0, 0.55, 1], colorSpace: .sRGB)!
    .draw(in: body, angle: -60)
// soft glow behind the front window
NSGradient(colors: [rgb(205, 185, 255, 0.40), rgb(205, 185, 255, 0)], atLocations: [0, 1],
           colorSpace: .sRGB)!
    .draw(fromCenter: NSPoint(x: 540, y: 420), radius: 0, toCenter: NSPoint(x: 540, y: 420), radius: 400, options: [])
NSGraphicsContext.restoreGraphicsState()

func window(_ r: NSRect, alpha: CGFloat, detail: Bool, radius: CGFloat = 34) {
    let path = NSBezierPath(roundedRect: r, xRadius: radius, yRadius: radius)
    NSGraphicsContext.saveGraphicsState()
    if detail {
        let s = NSShadow()
        s.shadowColor = .black.withAlphaComponent(0.4)
        s.shadowBlurRadius = 30
        s.shadowOffset = NSSize(width: 0, height: -14)
        s.set()
    }
    rgb(255, 255, 255, alpha).setFill()
    path.fill()
    NSGraphicsContext.restoreGraphicsState()
    guard detail else { return }
    NSGraphicsContext.saveGraphicsState()
    path.addClip()
    // title bar
    rgb(235, 232, 245).setFill()
    NSRect(x: r.minX, y: r.maxY - 70, width: r.width, height: 70).fill()
    for (i, c) in [rgb(255, 95, 87), rgb(254, 188, 46), rgb(40, 200, 64)].enumerated() {
        c.setFill()
        NSBezierPath(ovalIn: NSRect(x: r.minX + 34 + CGFloat(i) * 42, y: r.maxY - 49, width: 26, height: 26)).fill()
    }
    // content lines
    rgb(150, 135, 210).setFill()
    for (i, w) in [0.72, 0.55, 0.64].enumerated() {
        NSBezierPath(roundedRect: NSRect(x: r.minX + 40, y: r.maxY - 135 - CGFloat(i) * 52,
                                         width: (r.width - 80) * w, height: 22), xRadius: 11, yRadius: 11).fill()
    }
    NSGraphicsContext.restoreGraphicsState()
}

// Windows behind the one in focus, stepping back towards a vanishing point
// at the top left: each smaller, fainter and further away. Drawn back to front.
let front = NSRect(x: 314, y: 214, width: 500, height: 370)
let vanish = NSPoint(x: 236, y: 790)
let steps: [(pos: CGFloat, scale: CGFloat, alpha: CGFloat)] = [
    (0.86, 0.30, 0.10), (0.72, 0.42, 0.17), (0.53, 0.58, 0.27), (0.29, 0.78, 0.42),
]
for st in steps {
    let w = front.width * st.scale, h = front.height * st.scale
    let cx = front.midX + (vanish.x - front.midX) * st.pos
    let cy = front.midY + (vanish.y - front.midY) * st.pos
    window(NSRect(x: cx - w / 2, y: cy - h / 2, width: w, height: h),
           alpha: st.alpha, detail: false, radius: 34 * st.scale)
}
// The window in focus.
window(front, alpha: 1, detail: true)

try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: out))
