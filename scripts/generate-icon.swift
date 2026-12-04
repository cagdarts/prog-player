// Renders the ProgPlayer app icon: a charcoal-to-near-black rounded square
// (same vertical gradient recipe as HeaderView's background) with a bold
// Georgia italic "P" in the app's signature red — the same monogram-tile
// visual language already used for each channel (C/W/D). Run with:
//   swift scripts/generate-icon.swift Resources/AppIcon-1024.png
import AppKit

let canvasSize: CGFloat = 1024
let cornerRadius: CGFloat = 224

let outputPath = CommandLine.arguments.count > 1
    ? CommandLine.arguments[1] : "AppIcon-1024.png"

let image = NSImage(size: NSSize(width: canvasSize, height: canvasSize))
image.lockFocus()

guard let ctx = NSGraphicsContext.current?.cgContext else {
    fatalError("no graphics context")
}
let colorSpace = CGColorSpaceCreateDeviceRGB()
let rect = CGRect(x: 0, y: 0, width: canvasSize, height: canvasSize)

// Squircle background, clipped so nothing below draws outside the rounded corners.
let path = NSBezierPath(roundedRect: rect, xRadius: cornerRadius, yRadius: cornerRadius)
path.addClip()

// Background: HeaderView's gradient (#3A3A3A -> #2B2B2B -> #232323), top to bottom.
let bgColors = [
    NSColor(srgbRed: 0x3A / 255.0, green: 0x3A / 255.0, blue: 0x3A / 255.0, alpha: 1).cgColor,
    NSColor(srgbRed: 0x2B / 255.0, green: 0x2B / 255.0, blue: 0x2B / 255.0, alpha: 1).cgColor,
    NSColor(srgbRed: 0x23 / 255.0, green: 0x23 / 255.0, blue: 0x23 / 255.0, alpha: 1).cgColor,
] as CFArray
let bgGradient = CGGradient(colorsSpace: colorSpace, colors: bgColors, locations: [0, 0.5, 1.0])!
ctx.drawLinearGradient(
    bgGradient,
    start: CGPoint(x: canvasSize / 2, y: canvasSize),
    end: CGPoint(x: canvasSize / 2, y: 0),
    options: [])

// Web-2.0 gloss highlight across the top, same recipe as the artwork tiles.
let glossColors = [
    NSColor.white.withAlphaComponent(0.24).cgColor,
    NSColor.white.withAlphaComponent(0.0).cgColor,
] as CFArray
let glossGradient = CGGradient(colorsSpace: colorSpace, colors: glossColors, locations: [0, 0.55])!
ctx.drawLinearGradient(
    glossGradient,
    start: CGPoint(x: canvasSize / 2, y: canvasSize),
    end: CGPoint(x: canvasSize / 2, y: 0),
    options: [])

// "P" monogram: Georgia Bold Italic in the app's signature red, same treatment
// as each channel's monogram tile (Theme.display + white/red text-shadow).
guard let font = NSFont(name: "Georgia-BoldItalic", size: 760) else {
    fatalError("Georgia-BoldItalic not found")
}
let red = NSColor(srgbRed: 0xD5 / 255.0, green: 0x10 / 255.0, blue: 0x07 / 255.0, alpha: 1)

let attrs: [NSAttributedString.Key: Any] = [
    .font: font,
    .foregroundColor: red,
]
let glyph = "P"
let attrString = NSAttributedString(string: glyph, attributes: attrs)

// Draw via Core Text directly: CTLineDraw positions glyphs relative to the
// baseline set as ctx.textPosition, the same frame CTLineGetBounds reports
// in — so centering on the tight glyph-path bounds actually lines up with
// what gets drawn. (NSAttributedString.draw(at:) positions the font's full
// ascender-to-descender line box instead, which is why the first pass drew
// the "P" sitting high with dead space below it.)
let line = CTLineCreateWithAttributedString(attrString)
let glyphBounds = CTLineGetBoundsWithOptions(line, .useGlyphPathBounds)

let baselineX = (canvasSize - glyphBounds.width) / 2 - glyphBounds.minX
let baselineY = (canvasSize - glyphBounds.height) / 2 - glyphBounds.minY

ctx.saveGState()
ctx.setShadow(
    offset: CGSize(width: 0, height: -14), blur: 30,
    color: NSColor.black.withAlphaComponent(0.55).cgColor)
ctx.textPosition = CGPoint(x: baselineX, y: baselineY)
CTLineDraw(line, ctx)
ctx.restoreGState()

image.unlockFocus()

guard let tiff = image.tiffRepresentation,
    let bitmap = NSBitmapImageRep(data: tiff),
    let pngData = bitmap.representation(using: .png, properties: [:])
else {
    fatalError("failed to encode PNG")
}

try! pngData.write(to: URL(fileURLWithPath: outputPath))
print("wrote \(outputPath)")
