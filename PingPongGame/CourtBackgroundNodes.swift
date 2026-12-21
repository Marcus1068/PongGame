// CourtBackgroundNodes.swift
//
// The nodes of the backdrop behind the court that move after they are built,
// kept so the scene can animate them each frame.

import SpriteKit

/// The backdrop's layer and its moving parts.
struct CourtBackgroundNodes {
    /// A star of the starfield, with how near it is: near stars are larger,
    /// brighter and drift faster.
    struct Star {
        let node: SKSpriteNode
        let depth: CGFloat
    }

    /// Holds every backdrop node; sits between the court color and the
    /// center line.
    let layer = SKNode()
    /// The option and theme the layer was built for.
    var appliedBackground: CourtBackground?
    var appliedTheme: VisualTheme?
    /// Seconds the backdrop has moved; it stands still while paused.
    var time: TimeInterval = 0
    /// Cross lines of the Synthwave floor.
    var floorLines: [SKShapeNode] = []
    var stars: [Star] = []
    /// The reactive glows at the left and right edge.
    var edgeGlows: [SKSpriteNode] = []
}
