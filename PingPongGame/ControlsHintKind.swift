// ControlsHintKind.swift
//
// Decides which controls the hint under the court names on the Mac, iPhone
// and iPad: the keyboard or touch, or the connected game controllers.

/// Which controls the hint below the court describes.
enum ControlsHintKind: Equatable {
    /// The keyboard on the Mac, touch on iPhone and iPad.
    case builtIn
    /// A one-player match with a controller: every controller moves the player.
    case controller
    /// A two-player match with one controller: it moves the right paddle, and
    /// the keyboard or the left half of the screen moves the left one.
    case controllerAndBuiltIn
    /// A two-player match with two or more controllers, one for each paddle.
    case twoControllers

    /// The hint for a match with the given number of connected controllers.
    static func kind(isTwoPlayers: Bool, controllerCount: Int) -> ControlsHintKind {
        switch (isTwoPlayers, controllerCount) {
        case (_, ...0): .builtIn
        case (false, _): .controller
        case (true, 1): .controllerAndBuiltIn
        case (true, _): .twoControllers
        }
    }
}
