// GameMode.swift
//
// Match modes: one player against the computer, local multiplayer, or the
// endless practice mode against a wall.

import Foundation

/// Supported match modes for a game, including human-vs-AI and local multiplayer.
enum GameMode: String, CaseIterable, Codable, Identifiable {
    case onePlayer
    case twoPlayers
    /// One player returns the ball against a wall until they miss.
    case endless

    var id: String { rawValue }

    var title: String {
        switch self {
        case .onePlayer: String(localized: "1 Player")
        case .twoPlayers: String(localized: "2 Players")
        case .endless: String(localized: .modeEndlessTitle)
        }
    }

    var subtitle: String {
        switch self {
        case .onePlayer: String(localized: "vs Computer")
        case .twoPlayers: String(localized: "Local Multiplayer")
        case .endless: String(localized: .modeEndlessSubtitle)
        }
    }

    /// SF Symbol shown next to the mode's name.
    var symbolName: String {
        switch self {
        case .onePlayer: "person.fill"
        case .twoPlayers: "person.2.fill"
        case .endless: "infinity"
        }
    }

    /// Returns the player-facing name for a side in the context of the current game mode.
    func displayName(for side: WinnerSide) -> String {
        switch (self, side) {
        case (.onePlayer, .playerOne): String(localized: "Player")
        case (.onePlayer, .playerTwo): String(localized: "Computer")
        case (.twoPlayers, .playerOne): String(localized: "Player 1")
        case (.twoPlayers, .playerTwo): String(localized: "Player 2")
        case (.endless, .playerOne): String(localized: "Player")
        case (.endless, .playerTwo): String(localized: .endlessWallName)
        }
    }
}
