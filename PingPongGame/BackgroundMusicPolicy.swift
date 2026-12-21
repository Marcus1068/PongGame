// BackgroundMusicPolicy.swift
//
// When the background loop plays: only during a match, pausing with it, and
// never on the menus or the result screen, where the jingles play.

import Foundation

/// Decides what the background music does in each phase of the game.
enum BackgroundMusicPolicy {
    /// What the player should do with the loop.
    enum Action: Equatable {
        /// Play, or carry on where it paused.
        case play
        /// Hold the loop where it is, to carry on later.
        case pause
        /// Stop, so the next match starts the loop from the top.
        case stop
    }

    static func action(for phase: GamePhase, isEnabled: Bool) -> Action {
        guard isEnabled else { return .stop }
        switch phase {
        case .playing: return .play
        case .paused, .replaying: return .pause
        case .loading, .modeSelection, .winner: return .stop
        }
    }

    /// Loop volume at full music volume, so it stays under the game sounds.
    static let maximumLevel: Float = 0.55
}
