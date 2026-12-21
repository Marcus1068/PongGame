// ControllerRumbleTargets.swift
//
// Decides which connected controllers feel a vibration. Controllers belong to
// sides the same way they move paddles: in a two-player match the first
// controller plays the right paddle (player one) and the second the left one;
// in a one-player match every controller plays player one.

import Foundation

enum ControllerRumbleTargets {
    /// The positions in the ordered controller list that vibrate.
    /// - Parameters:
    ///   - side: The side the event concerns, or `nil` for an event every
    ///     player should feel.
    ///   - isTwoPlayers: Whether two people share the court.
    ///   - controllerCount: How many controllers are connected.
    static func indices(for side: WinnerSide?, isTwoPlayers: Bool, controllerCount: Int) -> [Int] {
        let playing = isTwoPlayers ? min(controllerCount, 2) : controllerCount
        let all = Array(0..<max(playing, 0))
        guard let side else { return all }
        if isTwoPlayers {
            let index = side == .playerOne ? 0 : 1
            return index < playing ? [index] : []
        }
        // The computer plays player two and holds no controller.
        return side == .playerOne ? all : []
    }
}
