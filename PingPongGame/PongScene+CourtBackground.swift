// PongScene+CourtBackground.swift
//
// Draws the chosen backdrop behind the court and animates it: the Synthwave
// floor glides, stars drift, and the reactive glow follows the rally. Reduce
// Motion holds drifting backdrops still and skips the hit ripples.

import SpriteKit

extension PongScene {
    /// Adds the backdrop layer between the court color and the center line.
    func setupCourtBackground() {
        courtBackgroundNodes.layer.zPosition = -1.5
        addChild(courtBackgroundNodes.layer)
        rebuildCourtBackground()
    }

    /// Rebuilds the backdrop when its option or the theme changed.
    func applyCourtBackgroundIfNeeded() {
        guard courtBackgroundNodes.appliedBackground != chosenCourtBackground
            || courtBackgroundNodes.appliedTheme != currentVisualTheme else { return }
        rebuildCourtBackground()
    }

    /// Builds the backdrop's nodes for the current option, theme and court size.
    func rebuildCourtBackground() {
        let background = chosenCourtBackground
        let theme = currentVisualTheme
        let layer = courtBackgroundNodes.layer
        layer.removeAllChildren()
        courtBackgroundNodes.floorLines = []
        courtBackgroundNodes.stars = []
        courtBackgroundNodes.edgeGlows = []
        courtBackgroundNodes.appliedBackground = background
        courtBackgroundNodes.appliedTheme = theme
        guard frame.width > 0, frame.height > 0 else { return }

        switch background {
        case .plain:
            break
        case .courtMarkings:
            layer.addChild(CourtBackgroundBuilder.markings(in: frame, theme: theme))
        case .crtScreen:
            layer.addChild(CourtBackgroundBuilder.crtScreen(in: frame, theme: theme))
        case .synthwaveGrid:
            let grid = CourtBackgroundBuilder.synthwaveGrid(in: frame, theme: theme)
            layer.addChild(grid.node)
            courtBackgroundNodes.floorLines = grid.crossLines
        case .reactiveGlow:
            let glow = CourtBackgroundBuilder.reactiveGlow(in: frame, theme: theme)
            layer.addChild(glow.node)
            courtBackgroundNodes.edgeGlows = glow.edgeGlows
        case .starfield:
            let field = CourtBackgroundBuilder.starfield(in: frame)
            layer.addChild(field.node)
            courtBackgroundNodes.stars = field.stars
        }
        placeFloorLines()
    }

    /// Moves the backdrop on by one frame. It stands still while the game is
    /// paused or a replay runs.
    func updateCourtBackground(deltaTime: TimeInterval) {
        let isFrozen = isReplayingLastPoint || gameState?.gamePhase == .paused
        let drifts = !isFrozen && !reducesMotion
        if drifts {
            courtBackgroundNodes.time += deltaTime
            driftStars(by: deltaTime)
        }
        placeFloorLines()
        if !isFrozen {
            updateEdgeGlows(deltaTime: deltaTime)
        }
    }

    /// Sends a ripple across the court from a paddle hit, for the reactive
    /// backdrop. Reduce Motion skips it, since it spreads over the court.
    func addCourtBackgroundRipple(at point: CGPoint, color: SKColor) {
        guard courtBackgroundNodes.appliedBackground == .reactiveGlow, !reducesMotion else { return }
        courtBackgroundNodes.layer.addChild(CourtBackgroundBuilder.ripple(at: point, color: color))
    }

    /// The option the player chose.
    var chosenCourtBackground: CourtBackground {
        gameState?.courtBackground ?? .standard
    }

    // MARK: - Animation

    private func placeFloorLines() {
        guard !courtBackgroundNodes.floorLines.isEmpty else { return }
        let horizon = frame.midY
        let floorHeight = horizon - frame.minY
        for (index, line) in courtBackgroundNodes.floorLines.enumerated() {
            let progress = SynthwaveFloor.progress(ofLine: index, at: courtBackgroundNodes.time)
            line.position.y = horizon - SynthwaveFloor.depth(forProgress: progress) * floorHeight
            line.alpha = SynthwaveFloor.opacity(forProgress: progress)
        }
    }

    private func driftStars(by deltaTime: TimeInterval) {
        guard !courtBackgroundNodes.stars.isEmpty else { return }
        // About as fast on every screen: a near star crosses the court in a minute.
        let speed = frame.width / 60
        for star in courtBackgroundNodes.stars {
            star.node.position.x -= star.depth * speed * CGFloat(deltaTime)
            if star.node.position.x < frame.minX {
                star.node.position.x += frame.width
            }
        }
    }

    /// Lights the glow at the end the ball flies toward, brighter the longer
    /// the rally, and lets the other fade out.
    private func updateEdgeGlows(deltaTime: TimeInterval) {
        guard courtBackgroundNodes.edgeGlows.count == 2 else { return }
        let heat = CGFloat(min(rallyHitCount, 8)) / 8
        let towardRight = ballVelocity.dx > 0
        let blend = min(1, CGFloat(deltaTime) * 4)
        for (index, glow) in courtBackgroundNodes.edgeGlows.enumerated() {
            let isTarget = (index == 1) == towardRight
            let target: CGFloat = isTarget ? 0.04 + 0.12 * heat : 0
            glow.alpha += (target - glow.alpha) * blend
            glow.position.y += (ball.position.y - glow.position.y) * blend
        }
    }
}
