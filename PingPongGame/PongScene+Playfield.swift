// PongScene+Playfield.swift
//
// The part of the scene the ball and paddles play in. On the Mac the toolbar
// runs across the whole top of the window, so the court ends below it, and it
// keeps clear of the window's rounded bottom corners. Elsewhere the whole
// scene is the court.

import SpriteKit

extension PongScene {
    /// The area the ball bounces in and the paddles move in. The court
    /// background still fills the whole scene.
    var playfield: CGRect {
        #if os(macOS)
        let insets = GameConfig.macPlayfieldInsets
        // The scene also runs under the title bar, which the toolbar sits below.
        let titleBarHeight = view?.safeAreaInsets.top ?? 0
        let top = titleBarHeight + insets.top
        let height = frame.height - top - insets.bottom
        // A window too short for the insets keeps the whole scene.
        guard height > basePaddleHeight else { return frame }
        return CGRect(x: frame.minX, y: frame.minY + insets.bottom, width: frame.width, height: height)
        #else
        return frame
        #endif
    }
}
