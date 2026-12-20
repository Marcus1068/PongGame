// PaddleZone.swift
//
// The horizontal range a paddle may use. A paddle starts at its baseline near
// the side wall and, with free movement on, may move toward the net up to a
// safety distance from the center line. On a partly folded dual-screen iPhone
// the fold is the net, so the distance is measured from the fold's edges.

import CoreGraphics

/// The court's layout across its width, and where each paddle may be in it.
struct PaddleZone {
    /// Gap kept clear on each side of the net, as a fraction of the court
    /// width. Both paddles together leave a quarter of the court free.
    static let netClearanceFraction: CGFloat = 0.12

    /// The scene frame.
    let court: CGRect
    /// Distance from each side wall to the paddle's baseline on that side.
    let edgeInsets: PaddleEdgeInsets
    /// The paddle's width, so its front face keeps the gap.
    let paddleWidth: CGFloat
    /// The fold's horizontal span, or `nil` on a flat display.
    let fold: ClosedRange<CGFloat>?

    /// The range of x positions for the center of `side`'s paddle:
    /// `.playerOne` is the right paddle, `.playerTwo` the left one. Without
    /// free movement (`allowsAdvance` off) it holds only the baseline.
    func range(for side: WinnerSide, allowsAdvance: Bool) -> ClosedRange<CGFloat> {
        let baseline = baseline(for: side)
        guard allowsAdvance else { return baseline...baseline }
        let clearance = court.width * Self.netClearanceFraction + paddleWidth / 2
        switch side {
        case .playerOne:
            let netEdge = fold?.upperBound ?? court.midX
            return min(netEdge + clearance, baseline)...baseline
        case .playerTwo:
            let netEdge = fold?.lowerBound ?? court.midX
            return baseline...max(netEdge - clearance, baseline)
        }
    }

    /// The paddle's resting x position next to its side wall.
    func baseline(for side: WinnerSide) -> CGFloat {
        side == .playerOne ? court.maxX - edgeInsets.right : court.minX + edgeInsets.left
    }
}
