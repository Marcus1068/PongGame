// PaddleEdgeInsets.swift
//
// How far each paddle's baseline sits from its side wall. The two sides can
// differ: on a closed dual-screen iPhone the camera sits in one corner of the
// outer display, so only that side needs to keep the paddle clear of it.

import CoreGraphics

/// Distance from each side wall to the center of the paddle on that side.
struct PaddleEdgeInsets: Equatable {
    /// Inset of the left paddle (`.playerTwo`) from the left wall.
    var left: CGFloat
    /// Inset of the right paddle (`.playerOne`) from the right wall.
    var right: CGFloat

    /// The same inset on both sides.
    static func uniform(_ inset: CGFloat) -> PaddleEdgeInsets {
        PaddleEdgeInsets(left: inset, right: inset)
    }

    /// Insets for a phone in landscape. Each side keeps its paddle clear of
    /// what covers that side, such as the safe area, a camera or the Dynamic
    /// Island, and never comes closer to the wall than the compact phone inset.
    /// - Parameters:
    ///   - leftObstruction: Width covered at the left edge, in points.
    ///   - rightObstruction: Width covered at the right edge, in points.
    ///   - paddleWidth: Width of a paddle, so its outer face clears the area.
    static func landscapePhone(
        leftObstruction: CGFloat,
        rightObstruction: CGFloat,
        paddleWidth: CGFloat
    ) -> PaddleEdgeInsets {
        func inset(clearing obstruction: CGFloat) -> CGFloat {
            let clearance = obstruction + paddleWidth / 2 + GameConfig.phoneSafeAreaPaddlePadding
            return max(GameConfig.compactPhonePaddleEdgeInset, clearance)
        }
        return PaddleEdgeInsets(
            left: inset(clearing: leftObstruction),
            right: inset(clearing: rightObstruction)
        )
    }
}
