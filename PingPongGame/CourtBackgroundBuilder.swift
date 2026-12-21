// CourtBackgroundBuilder.swift
//
// Builds the nodes of each court backdrop for a court frame and a theme. All
// of them are faint, so the ball stays the brightest thing on screen.

import SpriteKit

enum CourtBackgroundBuilder {
    /// Opacity of the court markings' lines.
    static let markingsOpacity: CGFloat = 0.1
    /// Opacity of the CRT scanlines.
    static let scanlineOpacity: CGFloat = 0.035
    /// Stars in the starfield, and their pale blue.
    static let starCount = 46
    static let starColor = SKColor(red: 0.78, green: 0.82, blue: 1, alpha: 1)

    // MARK: Court markings

    /// A border, a center circle, dashed service lines at a quarter and three
    /// quarters of the width, and a line through the middle of each end.
    static func markings(in court: CGRect, theme: VisualTheme) -> SKNode {
        let node = SKNode()
        let color = theme.sceneCenterLineColor.withAlphaComponent(markingsOpacity)
        let inset = court.insetBy(dx: 10, dy: 10)
        let serviceLeft = court.minX + court.width * 0.25
        let serviceRight = court.minX + court.width * 0.75

        let solid = CGMutablePath()
        solid.addRect(inset)
        let radius = min(court.height * 0.14, court.width * 0.08)
        let circle = CGRect(x: court.midX - radius, y: court.midY - radius, width: 2 * radius, height: 2 * radius)
        solid.addEllipse(in: circle)
        solid.move(to: CGPoint(x: inset.minX, y: court.midY))
        solid.addLine(to: CGPoint(x: serviceLeft, y: court.midY))
        solid.move(to: CGPoint(x: serviceRight, y: court.midY))
        solid.addLine(to: CGPoint(x: inset.maxX, y: court.midY))
        node.addChild(strokedShape(solid, color: color))

        let service = CGMutablePath()
        for lineX in [serviceLeft, serviceRight] {
            service.move(to: CGPoint(x: lineX, y: inset.minY))
            service.addLine(to: CGPoint(x: lineX, y: inset.maxY))
        }
        node.addChild(strokedShape(service.copy(dashingWithPhase: 0, lengths: [4, 12]), color: color))
        return node
    }

    // MARK: CRT screen

    /// A faint tint in the middle, darker corners and fine scanlines.
    static func crtScreen(in court: CGRect, theme: VisualTheme) -> SKNode {
        let node = SKNode()
        let center = CGPoint(x: court.midX, y: court.midY)

        let tint = SKSpriteNode(texture: radialTexture(fadingOut: true), size: court.size)
        tint.color = theme.scenePlayerColor
        tint.colorBlendFactor = 1
        tint.alpha = 0.1
        tint.position = center
        node.addChild(tint)

        let vignette = SKSpriteNode(texture: radialTexture(fadingOut: false), size: court.size)
        vignette.color = .black
        vignette.colorBlendFactor = 1
        vignette.alpha = 0.55
        vignette.position = center
        node.addChild(vignette)

        let scanlines = CGMutablePath()
        var lineY = court.minY
        while lineY < court.maxY {
            scanlines.addRect(CGRect(x: court.minX, y: lineY, width: court.width, height: 1))
            lineY += 3
        }
        let lines = SKShapeNode(path: scanlines)
        lines.fillColor = SKColor.white.withAlphaComponent(scanlineOpacity)
        lines.strokeColor = .clear
        lines.lineWidth = 0
        node.addChild(lines)
        return node
    }

    // MARK: Synthwave grid

    /// Rails from the horizon toward the player, a soft glow above the
    /// horizon, and the cross lines, which the scene moves each frame.
    static func synthwaveGrid(
        in court: CGRect,
        theme: VisualTheme
    ) -> (node: SKNode, crossLines: [SKShapeNode]) {
        let node = SKNode()
        let horizon = court.midY
        let lineColor = theme.sceneOpponentColor

        let rails = CGMutablePath()
        for index in -SynthwaveFloor.railsPerSide ... SynthwaveFloor.railsPerSide {
            let rail = SynthwaveFloor.rail(index, courtWidth: court.width)
            rails.move(to: CGPoint(x: court.midX + rail.top, y: horizon))
            rails.addLine(to: CGPoint(x: court.midX + rail.bottom, y: court.minY))
        }
        let railNode = strokedShape(rails, color: lineColor.withAlphaComponent(0.13), width: 1)
        node.addChild(railNode)

        let glowHeight = court.height * 0.22
        let glow = SKSpriteNode(texture: verticalFadeTexture(), size: CGSize(width: court.width, height: glowHeight))
        glow.color = theme.scenePlayerColor
        glow.colorBlendFactor = 1
        glow.alpha = 0.08
        glow.position = CGPoint(x: court.midX, y: horizon + glowHeight / 2)
        node.addChild(glow)

        let crossLines = (0 ..< SynthwaveFloor.crossLineCount).map { _ in
            let line = CGMutablePath()
            line.move(to: CGPoint(x: court.minX, y: 0))
            line.addLine(to: CGPoint(x: court.maxX, y: 0))
            let shape = strokedShape(line, color: lineColor, width: 1)
            node.addChild(shape)
            return shape
        }
        return (node, crossLines)
    }

    // MARK: Reactive glow

    /// A soft glow at each end; the scene lights the one the ball flies
    /// toward, brighter as the rally grows.
    static func reactiveGlow(
        in court: CGRect,
        theme: VisualTheme
    ) -> (node: SKNode, edgeGlows: [SKSpriteNode]) {
        let node = SKNode()
        let size = CGSize(width: court.width * 1.6, height: court.width * 1.6)
        let ends = [(court.minX, theme.sceneOpponentColor), (court.maxX, theme.scenePlayerColor)]
        let glows = ends.map { edgeX, color in
            let glow = SKSpriteNode(texture: radialTexture(fadingOut: true), size: size)
            glow.color = color
            glow.colorBlendFactor = 1
            glow.alpha = 0
            glow.position = CGPoint(x: edgeX, y: court.midY)
            node.addChild(glow)
            return glow
        }
        return (node, glows)
    }

    /// A ring that spreads from a paddle hit and fades.
    static func ripple(at point: CGPoint, color: SKColor) -> SKShapeNode {
        let ring = SKShapeNode(circleOfRadius: 10)
        ring.position = point
        ring.strokeColor = color
        ring.fillColor = .clear
        ring.lineWidth = 2
        ring.alpha = 0.35
        let duration: TimeInterval = 1.1
        let spread = SKAction.customAction(withDuration: duration) { node, elapsed in
            guard let ring = node as? SKShapeNode else { return }
            let progress = CGFloat(elapsed) / CGFloat(duration)
            let radius = 10 + 110 * progress
            let bounds = CGRect(x: -radius, y: -radius, width: radius * 2, height: radius * 2)
            ring.path = CGPath(ellipseIn: bounds, transform: nil)
            ring.alpha = 0.35 * (1 - progress)
        }
        ring.run(.sequence([spread, .removeFromParent()]))
        return ring
    }

    // MARK: Starfield

    /// Small squares scattered over the court, dimmer and smaller the
    /// farther away they are.
    static func starfield(in court: CGRect) -> (node: SKNode, stars: [CourtBackgroundNodes.Star]) {
        let node = SKNode()
        let scale = max(1, court.height / 400)
        let stars = (0 ..< starCount).map { _ in
            let depth = CGFloat.random(in: 0.3 ... 1)
            let side = (depth > 0.75 ? 2 : 1) * 1.5 * scale
            let star = SKSpriteNode(color: starColor, size: CGSize(width: side, height: side))
            star.alpha = 0.12 + 0.28 * depth
            star.position = CGPoint(
                x: CGFloat.random(in: court.minX ... court.maxX),
                y: CGFloat.random(in: court.minY ... court.maxY)
            )
            node.addChild(star)
            return CourtBackgroundNodes.Star(node: star, depth: depth)
        }
        return (node, stars)
    }

    // MARK: Helpers

    private static func strokedShape(_ path: CGPath, color: SKColor, width: CGFloat = 2) -> SKShapeNode {
        let shape = SKShapeNode(path: path)
        shape.strokeColor = color
        shape.fillColor = .clear
        shape.lineWidth = width
        shape.isAntialiased = true
        return shape
    }

    /// A white circle that fades from opaque to clear toward its edge, or
    /// the other way round. Sprites tint it with their color.
    private static func radialTexture(fadingOut: Bool) -> SKTexture {
        gradientTexture(width: 128, height: 128) { context in
            let ordered = fadingOut ? whiteToClear : whiteToClear.reversed()
            guard let gradient = gradient(ordered) else { return }
            let center = CGPoint(x: 64, y: 64)
            context.drawRadialGradient(
                gradient,
                startCenter: center,
                startRadius: fadingOut ? 0 : 20,
                endCenter: center,
                endRadius: fadingOut ? 64 : 92,
                options: [.drawsAfterEndLocation]
            )
        }
    }

    /// White at the bottom, clear at the top.
    private static func verticalFadeTexture() -> SKTexture {
        gradientTexture(width: 4, height: 64) { context in
            guard let gradient = gradient(whiteToClear) else { return }
            context.drawLinearGradient(gradient, start: .zero, end: CGPoint(x: 0, y: 64), options: [])
        }
    }

    private static let whiteToClear = [SKColor.white.cgColor, SKColor.white.withAlphaComponent(0).cgColor]

    private static func gradient(_ colors: [CGColor]) -> CGGradient? {
        CGGradient(colorsSpace: nil, colors: colors as CFArray, locations: [0, 1])
    }

    private static func gradientTexture(width: Int, height: Int, draw: (CGContext) -> Void) -> SKTexture {
        guard let context = CGContext(
            data: nil,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: 0,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else { return SKTexture() }
        draw(context)
        guard let image = context.makeImage() else { return SKTexture() }
        return SKTexture(cgImage: image)
    }
}
