// TVRemoteCommands.swift
//
// What the Siri Remote's Back and Play/Pause buttons do in each game phase,
// following Apple's guidance for games on Apple TV.

import Foundation

/// Maps the remote's system buttons to game actions.
enum TVRemoteCommands {
    /// Back pauses and resumes a match and leaves the winner screen. It returns
    /// `nil` elsewhere so the system handles it, for example going Home from
    /// the start screen.
    static func exitAction(for gameState: GameState) -> (() -> Void)? {
        switch gameState.gamePhase {
        case .playing, .paused:
            { gameState.togglePause() }
        case .winner:
            { gameState.resetToMenu() }
        default:
            nil
        }
    }

    /// Play/Pause pauses and resumes a running match.
    static func playPauseAction(for gameState: GameState) -> (() -> Void)? {
        switch gameState.gamePhase {
        case .playing, .paused:
            { gameState.togglePause() }
        default:
            nil
        }
    }
}
