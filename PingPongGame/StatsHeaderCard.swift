// StatsHeaderCard.swift
//
// The card at the top of the Stats screen: a short introduction and chips
// for the current match setup.

import SwiftUI

/// Introduces the Stats screen and shows the mode, duration and AI style
/// that the next match uses.
struct StatsHeaderCard: View {
    var gameState: GameState
    /// Whether any match has been recorded, which picks the introduction.
    let hasHistory: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Retro Progress", systemImage: "chart.bar.xaxis")
                .font(.title2.bold())
                .foregroundStyle(.white)

            Text(hasHistory ? LocalizedStringResource.statsIntro : .statsIntroEmpty)
                .foregroundStyle(.retroBodyText)

            ChipFlowLayout {
                InfoChip(verbatim: gameState.gameMode.title, symbol: gameState.gameMode.symbolName)
                InfoChip(verbatim: gameState.matchDuration.title, symbol: "timer")
                InfoChip(verbatim: gameState.aiStyle.title, symbol: "brain")
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RetroCardBackground(colors: [.cyan.opacity(0.35), .purple.opacity(0.3)]))
    }
}
