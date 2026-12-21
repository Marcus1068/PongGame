// GameState+Announcements.swift
//
// Builds the VoiceOver messages for scored points, the end of a match and
// sudden-death overtime. GameState+Endless.swift announces Endless runs. The game view speaks each new `announcement`.

import Foundation

extension GameState {
    /// Both score cards as one sentence, also the score header's VoiceOver label.
    var spokenScore: String {
        let leading = leadingScoreTitle
        let trailing = trailingScoreTitle
        return String(localized: "Score \(leading) \(leadingScore), \(trailing) \(playerScore)")
    }

    /// Announces who won the point and the new score.
    func announcePoint(for side: WinnerSide, isMatchPoint: Bool = false) {
        let pointFor = String(localized: .pointAnnouncement(gameMode.displayName(for: side)))
        let matchPoint = isMatchPoint ? " " + String(localized: .matchPointHighlight) : ""
        announce("\(pointFor) \(spokenScore)\(matchPoint)")
    }

    /// Announces the winner together with the final score.
    func announceMatchEnd(winner: WinnerSide) {
        let wins = String(localized: "\(gameMode.displayName(for: winner)) Wins!")
        announce("\(wins) \(spokenScore)")
    }

    /// Hands a message to VoiceOver through the game view.
    func announce(_ text: String) {
        announcement = GameAnnouncement(text: text)
    }
}
