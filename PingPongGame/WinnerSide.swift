// WinnerSide.swift
//
// The two sides of the court.

import Foundation

/// Identifies the left/player-one side versus the right/player-two side of the match.
enum WinnerSide: String, Codable, Identifiable {
    case playerOne
    case playerTwo

    var id: String { rawValue }

    /// The side across the net.
    var opponent: WinnerSide {
        self == .playerOne ? .playerTwo : .playerOne
    }
}
