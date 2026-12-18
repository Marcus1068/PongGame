// WinnerMatchHighlights.swift
//
// Longest rally and speed boosts of the finished match, shown under the final
// score on the winner screen.

import SwiftUI

/// Match highlights on one line, or on two lines when the column is narrow.
struct WinnerMatchHighlights: View {
    let stats: MatchStatistics

    var body: some View {
        ViewThatFits(in: .horizontal) {
            Text(String(localized: "Longest Rally: \(stats.longestRally)   •   Boosts: \(stats.speedBoostsTriggered)"))
            VStack(spacing: 4) {
                Text(.winnerLongestRally(stats.longestRally))
                Text(.winnerBoosts(stats.speedBoostsTriggered))
            }
        }
        .font(.headline)
        .multilineTextAlignment(.center)
        .foregroundStyle(.white.opacity(0.72))
    }
}
