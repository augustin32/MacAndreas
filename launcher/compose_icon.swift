import AppKit
// usage: compose art.png out.png [px]
let a = CommandLine.arguments
let art = NSImage(contentsOf: URL(fileURLWithPath: a[1]))!
let px = a.count > 3 ? Int(a[3])! : 1024
let k = CGFloat(px) / 1024
let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: px, pixelsHigh: px, bitsPerSample: 8, samplesPerPixel: 4,
                           hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
NSGraphicsContext.current!.imageInterpolation = .high
func P(_ x: CGFloat, _ y: CGFloat) -> NSPoint { NSPoint(x: x * k, y: (1024 - y) * k) }
let body = NSBezierPath()
body.move(to: P(100, 330))
body.curve(to: P(330, 100), controlPoint1: P(100, 168), controlPoint2: P(168, 100))
body.line(to: P(694, 100))
body.curve(to: P(924, 330), controlPoint1: P(856, 100), controlPoint2: P(924, 168))
body.line(to: P(924, 694))
body.curve(to: P(694, 924), controlPoint1: P(924, 856), controlPoint2: P(856, 924))
body.line(to: P(330, 924))
body.curve(to: P(100, 694), controlPoint1: P(168, 924), controlPoint2: P(100, 856))
body.close()
NSGraphicsContext.saveGraphicsState()
let sh = NSShadow(); sh.shadowOffset = NSSize(width: 0, height: -12 * k); sh.shadowBlurRadius = 28 * k
sh.shadowColor = NSColor.black.withAlphaComponent(0.35); sh.set()
NSColor(calibratedRed: 0.93, green: 0.90, blue: 0.75, alpha: 1).setFill(); body.fill()
NSGraphicsContext.restoreGraphicsState()
NSGraphicsContext.saveGraphicsState()
body.addClip()
art.draw(in: NSRect(x: 100 * k, y: 100 * k, width: 824 * k, height: 824 * k), from: .zero, operation: .sourceOver, fraction: 1)
NSGraphicsContext.restoreGraphicsState()
NSColor.black.withAlphaComponent(0.12).setStroke(); body.lineWidth = 2 * k; body.stroke()
NSGraphicsContext.restoreGraphicsState()
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: a[2]))
