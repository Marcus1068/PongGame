// GameCenterArt/main.swift
//
// Draws the Game Center achievement and leaderboard images in the game's
// retro pixel style: a neon ring, CRT scanlines and a glowing pixel motif on
// a dark background. Each image is 1024 × 1024 without transparency, as App
// Store Connect expects. docs/GameCenter.md says which image goes where.
//
// Usage, from the repository root:
//   swiftc -O -o /tmp/gcart tools/GameCenterArt/main.swift
//   /tmp/gcart docs/appstore/game-center /tmp/game-center-overview.png
// The second argument is a contact sheet of all images for a quick look.

import CoreGraphics
import CoreText
import Foundation
import ImageIO
import UniformTypeIdentifiers

// MARK: - Colors and cells

struct RGB { let r, g, b: CGFloat
    init(_ hex: Int) { r = CGFloat((hex >> 16) & 0xFF) / 255; g = CGFloat((hex >> 8) & 0xFF) / 255; b = CGFloat(hex & 0xFF) / 255 }
    init(r: CGFloat, g: CGFloat, b: CGFloat) { self.r = r; self.g = g; self.b = b }
    func mix(_ o: RGB, _ t: CGFloat) -> RGB { RGB(r: r + (o.r - r) * t, g: g + (o.g - g) * t, b: b + (o.b - b) * t) }
    func cg(_ a: CGFloat = 1) -> CGColor { CGColor(srgbRed: r, green: g, blue: b, alpha: a) }
}
enum Paint { case gradient, white, solid(RGB), dim }
struct Cell { let x, y: Int; let paint: Paint }

let gridSize = 24
let canvas = 1024
let cellSize = 22
let origin = (canvas - gridSize * cellSize) / 2

struct Badge {
    let file: String; let title: String; let top: RGB; let bottom: RGB
    var cells: [Cell] = []
    init(_ file: String, _ title: String, _ top: Int, _ bottom: Int) { self.file = file; self.title = title; self.top = RGB(top); self.bottom = RGB(bottom) }
    mutating func stamp(_ rows: [String], _ x: Int, _ y: Int, scale: Int = 1, _ paint: Paint = .gradient) {
        precondition(Set(rows.map(\.count)).count == 1, "ragged sprite \(rows)")
        for (dy, row) in rows.enumerated() { for (dx, ch) in row.enumerated() where ch != "." {
            let p: Paint = ch == "+" ? .white : (ch == "o" ? .dim : paint)
            for sy in 0..<scale { for sx in 0..<scale { cells.append(Cell(x: x + dx * scale + sx, y: y + dy * scale + sy, paint: p)) } }
        } }
    }
    mutating func pixel(_ x: Int, _ y: Int, _ paint: Paint = .gradient) { cells.append(Cell(x: x, y: y, paint: paint)) }
    mutating func ring(cx: Double, cy: Double, inner: Double, outer: Double, _ paint: Paint = .gradient) {
        for y in 0..<gridSize { for x in 0..<gridSize {
            let d = hypot(Double(x) + 0.5 - cx, Double(y) + 0.5 - cy)
            if d >= inner && d <= outer { pixel(x, y, paint) }
        } }
    }
    func color(_ cell: Cell) -> RGB {
        switch cell.paint {
        case .gradient: top.mix(bottom, CGFloat(cell.y) / CGFloat(gridSize - 1))
        case .white: RGB(0xFFFFFF)
        case .dim: RGB(0xFFFFFF).mix(top, 0.35).mix(RGB(0x000000), 0.25)
        case .solid(let c): c
        }
    }
}

// MARK: - Sprites

let trophy = [
    "...##############...",
    "##.##############.##",
    "#..######++######..#",
    "#..#####+++######..#",
    "#..######++######..#",
    ".#.######++######.#.",
    "..#######++#######..",
    "...######++######...",
    "....#####++#####....",
    ".....####++####.....",
    "......##++++##......",
    ".......######.......",
    ".........##.........",
    ".........##.........",
    "........####........",
    ".......######.......",
    "......########......",
    ".....##########.....",
    ".....##########.....",
]
let digits: [Character: [String]] = [
    "1": [".#.", "##.", ".#.", ".#.", "###"],
    "2": ["###", "..#", "###", "#..", "###"],
]
let bolt = ["..###", ".###.", ".##..", "#####", "..##.", ".##..", ".#...", "#...."]
let star = [
    "....#....",
    "....#....",
    "...###...",
    "#########",
    ".#######.",
    "..#####..",
    "..##.##..",
    ".##...##.",
    ".#.....#.",
]
let sparkle = ["..#..", "..#..", "##+##", "..#..", "..#.."]
let gem = ["..#..", ".#+#.", "#####", ".###.", "..#.."]
let ball2 = ["++", "++"]
let ball4 = [".++.", "++++", "++++", ".++."]
let paddle = ["#", "#", "#", "#", "#", "#"]

// MARK: - Badges

let background = RGB(0x08070F)

var badges: [Badge] = []

var b = Badge("achievement-firstVictory", "Erster Sieg", 0xFFE15A, 0xFF8A1F)
b.stamp(trophy, 2, 2)
for (x, y) in [(1, 21), (22, 20), (21, 0), (0, 9)] { b.pixel(x, y, .white) }
badges.append(b)

b = Badge("achievement-rallyMaster", "Ballwechsel-Meister", 0x5BE7FF, 0x2F6BFF)
b.stamp(digits["1"]!, 5, 1, scale: 2, .white)
b.stamp(digits["2"]!, 13, 1, scale: 2, .white)
b.stamp(paddle, 1, 12); b.stamp(paddle, 22, 12)
for (x, y) in [(3, 14), (5, 16), (7, 18), (9, 20), (11, 21), (13, 20), (15, 18), (17, 16)] { b.pixel(x, y, .dim) }
b.stamp(ball2, 19, 14)
badges.append(b)

b = Badge("achievement-speedJunkie", "Tempojunkie", 0xFFB020, 0xFF3D7F)
// The ball with fading afterimages, like its trail in the game.
let trailBase = RGB(0xFF6A5A)
b.stamp(["####", "####", "####", "####"], 12, 10, .solid(trailBase.mix(background, 0.12)))
b.stamp(["###", "###", "###"], 8, 11, .solid(trailBase.mix(background, 0.35)))
b.stamp(["##", "##"], 5, 11, .solid(trailBase.mix(background, 0.58)))
b.stamp(ball4, 17, 10)
b.stamp(bolt, 4, 1); b.stamp(bolt, 15, 15)
badges.append(b)

b = Badge("achievement-tactician", "Taktiker", 0xC39BFF, 0x6A4CFF)
b.stamp(gem, 7, 7, scale: 2)
let redX = RGB(0xFF4D6D)
b.ring(cx: 12, cy: 12, inner: 8.3, outer: 9.9, .solid(redX))
for i in -6...5 { b.pixel(12 + i, 12 + i, .solid(redX)); b.pixel(12 + i - 1, 12 + i, .solid(redX)) }
badges.append(b)

b = Badge("achievement-marathon", "Marathon-Match", 0x6CF5B0, 0x14B3A0)
b.ring(cx: 11, cy: 14, inner: 7.0, outer: 8.4)
b.stamp(["###", "###"], 9, 2); b.pixel(10, 4); b.pixel(10, 5)
for (x, y) in [(10, 7), (10, 20), (4, 13), (17, 13)] { b.pixel(x, y, .dim) }
for y in 9...13 { b.pixel(10, y, .white) }
for x in 11...14 { b.pixel(x, 13, .white) }
b.stamp(["..#..", "..#..", "#####", "..#..", "..#.."], 18, 1, .white)
badges.append(b)

b = Badge("achievement-collector", "Sammler", 0xFF73CB, 0xA24BFF)
b.stamp(star, 8, 8)
let gemColors = [0x5BE7FF, 0xFFE15A, 0x6CF5B0, 0xFF8A3D, 0xC39BFF, 0xFF4D6D]
for (i, hex) in gemColors.enumerated() {
    let a = Double(i) / Double(gemColors.count) * 2 * .pi - .pi / 2
    let cx = Int((12 + 9 * cos(a)).rounded()) - 2, cy = Int((12 + 9 * sin(a)).rounded()) - 2
    b.stamp(gem, cx, cy, .solid(RGB(hex)))
}
badges.append(b)

b = Badge("leaderboard-endless", "Bestenliste Endlos-Rekord", 0xFFA23D, 0xFF3D8B)
var marked = Set<[Int]>()
for step in 0..<720 {
    let t = Double(step) / 720 * 2 * .pi
    let d = 1 + sin(t) * sin(t)
    let px = 12 + 10.6 * cos(t) / d, py = 12 + 10.6 * sin(t) * cos(t) / d
    for (ox, oy) in [(-0.45, -0.45), (0.45, 0.45), (-0.45, 0.45), (0.45, -0.45)] {
        let cell = [Int((px + ox).rounded(.down)), Int((py + oy).rounded(.down))]
        if !marked.contains(cell) { marked.insert(cell); b.pixel(cell[0], cell[1]) }
    }
}
b.stamp(ball2, 16, 5, .white)
badges.append(b)

b = Badge("leaderboard-wins", "Bestenliste Siege", 0xFFE15A, 0x3FC8FF)
b.stamp(star, 8, 3)
b.stamp(sparkle, 2, 9); b.stamp(sparkle, 17, 11)
let sideBlock = Paint.solid(RGB(0x3FC8FF).mix(RGB(0x08070F), 0.35))
for y in 14...22 { for x in 9...14 { b.pixel(x, y) } }
for y in 17...22 { for x in 3...8 { b.pixel(x, y, sideBlock) } }
for y in 19...22 { for x in 15...20 { b.pixel(x, y, sideBlock) } }
b.stamp(digits["1"]!, 10, 16, .white)
badges.append(b)

// MARK: - Rendering

func render(_ badge: Badge, size: Int) -> CGImage {
    let ctx = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0,
                        space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
    let s = CGFloat(size) / CGFloat(canvas)
    ctx.scaleBy(x: s, y: s)
    // Flip so y grows downward like the sprite grids.
    ctx.translateBy(x: 0, y: CGFloat(canvas)); ctx.scaleBy(x: 1, y: -1)
    ctx.setFillColor(background.cg()); ctx.fill(CGRect(x: 0, y: 0, width: canvas, height: canvas))
    let center = CGPoint(x: 512, y: 512)
    // Soft tinted glow behind the motif.
    let glow = CGGradient(colorsSpace: nil, colors: [badge.top.mix(background, 0.78).cg(), background.cg()] as CFArray, locations: [0, 1])!
    ctx.drawRadialGradient(glow, startCenter: center, startRadius: 0, endCenter: center, endRadius: 470, options: [])
    // CRT scanlines inside the badge.
    ctx.saveGState()
    ctx.addEllipse(in: CGRect(x: 92, y: 92, width: 840, height: 840)); ctx.clip()
    ctx.setFillColor(CGColor(gray: 0, alpha: 0.22))
    for y in stride(from: 0, to: canvas, by: 8) { ctx.fill(CGRect(x: 0, y: y, width: canvas, height: 3)) }
    ctx.restoreGState()
    // Neon ring.
    let ringGradient = CGGradient(colorsSpace: nil, colors: [badge.top.cg(), badge.bottom.cg()] as CFArray, locations: [0, 1])!
    ctx.saveGState()
    ctx.setShadow(offset: .zero, blur: 40, color: badge.top.cg(0.9))
    ctx.setLineWidth(24); ctx.setStrokeColor(badge.top.mix(badge.bottom, 0.5).cg())
    ctx.strokeEllipse(in: CGRect(x: 76, y: 76, width: 872, height: 872))
    ctx.restoreGState()
    ctx.saveGState()
    ctx.setLineWidth(24); ctx.addEllipse(in: CGRect(x: 76, y: 76, width: 872, height: 872))
    ctx.replacePathWithStrokedPath(); ctx.clip()
    ctx.drawLinearGradient(ringGradient, start: CGPoint(x: 512, y: 64), end: CGPoint(x: 512, y: 960), options: [])
    ctx.restoreGState()
    ctx.setLineWidth(4); ctx.setStrokeColor(badge.top.cg(0.3))
    ctx.strokeEllipse(in: CGRect(x: 116, y: 116, width: 792, height: 792))
    // Pixels: a glow pass, then crisp cells.
    func rect(_ c: Cell) -> CGRect { CGRect(x: origin + c.x * cellSize, y: origin + c.y * cellSize, width: cellSize, height: cellSize) }
    for pass in 0..<2 {
        ctx.saveGState()
        for cell in badge.cells {
            let color = badge.color(cell)
            if pass == 0 { ctx.setShadow(offset: .zero, blur: 28, color: color.cg(0.85)) }
            ctx.setFillColor(color.cg()); ctx.fill(rect(cell))
        }
        ctx.restoreGState()
    }
    return ctx.makeImage()!
}

func write(_ image: CGImage, to url: URL) {
    let dest = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil)!
    CGImageDestinationAddImage(dest, image, nil); precondition(CGImageDestinationFinalize(dest))
}

let outDir = URL(fileURLWithPath: CommandLine.arguments[1])
let overviewURL = URL(fileURLWithPath: CommandLine.arguments[2])
for badge in badges {
    let cellsOutside = badge.cells.filter { $0.x < 0 || $0.y < 0 || $0.x >= gridSize || $0.y >= gridSize }
    precondition(cellsOutside.isEmpty, "\(badge.file) has cells outside the grid: \(cellsOutside.prefix(3))")
    write(render(badge, size: 1024), to: outDir.appending(path: "\(badge.file).png"))
}

// Overview sheet: four by two, with titles.
let tile = 300, pad = 24, label = 44
let sheetW = 4 * tile + 5 * pad, sheetH = 2 * (tile + label) + 3 * pad
let sheet = CGContext(data: nil, width: sheetW, height: sheetH, bitsPerComponent: 8, bytesPerRow: 0,
                      space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
sheet.setFillColor(RGB(0x1C1C22).cg()); sheet.fill(CGRect(x: 0, y: 0, width: sheetW, height: sheetH))
for (i, badge) in badges.enumerated() {
    let col = i % 4, row = i / 4
    let x = pad + col * (tile + pad)
    let yTop = pad + row * (tile + label + pad)
    let y = sheetH - yTop - tile
    sheet.saveGState()
    sheet.addEllipse(in: CGRect(x: x, y: y, width: tile, height: tile)); sheet.clip()
    sheet.draw(render(badge, size: tile), in: CGRect(x: x, y: y, width: tile, height: tile))
    sheet.restoreGState()
    let font = CTFontCreateWithName("Helvetica-Bold" as CFString, 20, nil)
    let text = NSAttributedString(string: badge.title, attributes: [.init(kCTFontAttributeName as String): font, .init(kCTForegroundColorAttributeName as String): CGColor(gray: 0.92, alpha: 1)])
    let line = CTLineCreateWithAttributedString(text)
    let width = CTLineGetTypographicBounds(line, nil, nil, nil)
    sheet.textPosition = CGPoint(x: CGFloat(x) + (CGFloat(tile) - width) / 2, y: CGFloat(y - 30))
    CTLineDraw(line, sheet)
}
write(sheet.makeImage()!, to: overviewURL)
print("done", badges.count)
