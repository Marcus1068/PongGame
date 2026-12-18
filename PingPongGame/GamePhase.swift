// GamePhase.swift
//
// Phases the app moves through during a session.

import Foundation

/// High-level phases the app can move through while loading, playing, replaying, and finishing a match.
enum GamePhase: Equatable {
    case loading
    case modeSelection
    case playing
    case paused
    case replaying
    case winner(WinnerSide)
}
