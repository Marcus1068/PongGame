// ActiveSheet.swift
//
// The secondary screens the app presents over the game.

import Foundation

/// Identifies which secondary screen is currently being presented.
enum ActiveSheet: String, Identifiable {
    case about
    case options
    case stats

    var id: String { rawValue }
}
