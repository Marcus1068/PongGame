// GameState+Display.swift
//
// Read-only values derived from the game state for the HUD, menus and overlays.

import Foundation

extension GameState {
    var isPaused: Bool {
        gamePhase == .paused
    }

    /// Convenience flag for code that still needs a simple mono-vs-color theme check.
    var isBlackAndWhite: Bool {
        visualTheme == .minimalMono
    }

    /// Indicates whether the app has moved beyond loading and mode selection into a match flow.
    var hasStarted: Bool {
        switch gamePhase {
        case .loading, .modeSelection:
            false
        default:
            true
        }
    }

    /// True while a match exists in a state that can be played, paused, or replayed.
    var isGameActive: Bool {
        switch gamePhase {
        case .playing, .paused, .replaying:
            true
        case .loading, .modeSelection, .winner:
            false
        }
    }

    /// Title of the left score card: the opponent, or the record in Endless.
    var leadingScoreTitle: String {
        gameMode == .endless ? String(localized: .endlessBestTitle) : opponentDisplayName
    }

    /// Value of the left score card. In Endless it is the record, which the
    /// running count takes over once it passes it.
    var leadingScore: Int {
        gameMode == .endless ? max(lifetimeStats.bestEndlessRun, playerScore) : opponentScore
    }

    /// Title of the right score card: the player, or the returns in Endless.
    var trailingScoreTitle: String {
        gameMode == .endless ? String(localized: .endlessReturnsTitle) : playerDisplayName
    }

    var opponentDisplayName: String {
        gameMode.displayName(for: .playerTwo)
    }

    var playerDisplayName: String {
        gameMode.displayName(for: .playerOne)
    }

    /// Localized winner label derived from the active mode and winning side.
    var winnerText: String? {
        guard let winningSide else { return nil }
        return gameMode.displayName(for: winningSide)
    }

    /// Formats the match clock and switches to `OT` once a tied timed match enters sudden death.
    var formattedTimer: String? {
        guard let remainingMatchTime else { return nil }
        if remainingMatchTime <= 0, currentMatchStats.reachedOvertime {
            return "OT"
        }

        let totalSeconds = max(Int(remainingMatchTime.rounded(.down)), 0)
        return Duration.seconds(totalSeconds).formatted(.time(pattern: .minuteSecond))
    }
}
