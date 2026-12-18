// GameMode.swift
//
// Match modes: one player against the computer or local multiplayer.

import Foundation

/// Supported match modes for a game, including human-vs-AI and local multiplayer.
enum GameMode: String, CaseIterable, Codable, Identifiable {
    case onePlayer
    case twoPlayers

    var id: String { rawValue }

    var title: String {
        switch self {
        case .onePlayer: String(localized: "1 Player")
        case .twoPlayers: String(localized: "2 Players")
        }
    }

    var subtitle: String {
        switch self {
        case .onePlayer: String(localized: "vs Computer")
        case .twoPlayers: String(localized: "Local Multiplayer")
        }
    }

    /// Returns the player-facing name for a side in the context of the current game mode.
    func displayName(for side: WinnerSide) -> String {
        switch (self, side) {
        case (.onePlayer, .playerOne): String(localized: "Player")
        case (.onePlayer, .playerTwo): String(localized: "Computer")
        case (.twoPlayers, .playerOne): String(localized: "Player 1")
        case (.twoPlayers, .playerTwo): String(localized: "Player 2")
        }
    }
}
