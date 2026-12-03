import AppKit

func render(_ w: Int, _ h: Int, _ path: String, _ draw: () -> Void) {
  let ctx = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: 0,
    space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
  NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: false)
  NSColor(srgbRed: 0x0F/255, green: 0x17/255, blue: 0x2A/255, alpha: 1).setFill()
  NSRect(x: 0, y: 0, width: w, height: h).fill()
  draw()
  let png = NSBitmapImageRep(cgImage: ctx.makeImage()!).representation(using: .png, properties: [:])!
  try! png.write(to: URL(fileURLWithPath: path))
}

func bolt(_ cx: CGFloat, _ cy: CGFloat, _ s: CGFloat) {
  let pts: [(CGFloat, CGFloat)] = [(0.10, 0.50), (-0.28, -0.07), (-0.02, -0.07), (-0.10, -0.50), (0.28, 0.07), (0.02, 0.07)]
  let p = NSBezierPath()
  p.move(to: NSPoint(x: cx + pts[0].0 * s, y: cy + pts[0].1 * s))
  for q in pts.dropFirst() { p.line(to: NSPoint(x: cx + q.0 * s, y: cy + q.1 * s)) }
  p.close()
  NSColor(srgbRed: 0x10/255, green: 0xB9/255, blue: 0x81/255, alpha: 1).setFill()
  p.fill()
}

func text(_ t: String, _ x: CGFloat, _ y: CGFloat, _ size: CGFloat) {
  (t as NSString).draw(at: NSPoint(x: x, y: y), withAttributes: [
    .font: NSFont.systemFont(ofSize: size, weight: .heavy), .foregroundColor: NSColor.white])
}

render(1024, 1024, "assets/icons/app_icon.png") { bolt(512, 512, 580) }
render(512, 512, "docs/playstore/icon_512.png") { bolt(256, 256, 290) }
render(1024, 500, "docs/playstore/feature_graphic_1024x500.png") {
  bolt(210, 250, 330)
  text("KicksStore", 370, 240, 100)
  text("Temukan Sepatu Impianmu", 376, 175, 40)
}
