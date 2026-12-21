// StatsView.swift
//
// Stats and progression sheet for PingPong Retro. It summarizes lifetime
// performance, surfaces the current match when relevant, and shows achievements
// plus the local leaderboard stored in `GameState`.

import SwiftUI

/// Progress dashboard that presents match history, achievements, and leaderboard
/// data in a single retro-styled sheet.
struct StatsView: View {
    var gameState: GameState
    let onDismiss: () -> Void
    /// Opens the Game Center dashboard, or `nil` while no player is signed in.
    var onShowGameCenter: (() -> Void)?

    @State private var scrollPosition = ScrollPosition()

    private let summaryColumns = Array(
        repeating: GridItem(.flexible(), spacing: 12),
        count: SheetLayout.summaryColumnCount
    )

    /// Indicates whether enough persistent progress exists to show history-based
    /// sections instead of the first-match empty state.
    private var hasHistory: Bool {
        gameState.lifetimeStats.gamesPlayed > 0 || !gameState.leaderboard.isEmpty || !gameState.achievements.isEmpty
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    #if os(tvOS)
                    TVScreenTitle("Stats & Progress")
                    #endif
                    StatsHeaderCard(gameState: gameState, hasHistory: hasHistory)
                        .tvScrollStop()

                    LazyVGrid(columns: summaryColumns, spacing: 12) {
                        summaryCard(
                            title: "Games Played",
                            value: "\(gameState.lifetimeStats.gamesPlayed)",
                            symbol: "gamecontroller.fill"
                        )
                        summaryCard(title: "Wins", value: "\(gameState.lifetimeStats.wins)", symbol: "trophy.fill")
                        summaryCard(
                            title: "Longest Rally",
                            value: "\(gameState.lifetimeStats.longestRally)",
                            symbol: "bolt.fill"
                        )
                        summaryCard(
                            title: "Replays Viewed",
                            value: "\(gameState.lifetimeStats.totalReplaysViewed)",
                            symbol: "gobackward"
                        )
                    }
                    .tvScrollStop()

                    if let onShowGameCenter {
                        Button(
                            String(localized: .gameCenterButton),
                            systemImage: "trophy.circle",
                            action: onShowGameCenter
                        )
                            .buttonStyle(.bordered)
                            .tint(.cyan)
                    }

                    if hasHistory {
                        SheetColumns {
                            if gameState.hasStarted || gameState.winningSide != nil {
                                currentMatchCard
                                    .tvScrollStop()
                            }
                            lifetimeBreakdownCard.tvScrollStop()
                            // Balances the columns; a single column ends with it.
                            if SheetLayout.usesTwoColumns { leaderboardCard.tvScrollStop() }
                        } trailing: {
                            achievementsCard.tvScrollStop()
                            if !SheetLayout.usesTwoColumns { leaderboardCard.tvScrollStop() }
                        }
                    } else {
                        SheetColumns {
                            emptyStateCard.tvScrollStop()
                        } trailing: {
                            currentSetupCard.tvScrollStop()
                        }
                    }
                }
                .padding(20)
                .frame(maxWidth: SheetLayout.contentWidth, alignment: .leading)
                .frame(maxWidth: .infinity)
            }
            .scrollPosition($scrollPosition)
            .background(RetroSheetBackground())
            .navigationTitle("Stats & Progress")
            .toolbar {
                SheetDoneToolbarItem(onDismiss: onDismiss)
            }
            #if os(tvOS)
            // The bar's title would stay put while the page scrolls under it;
            // the page shows its own heading, and Back closes it.
            .toolbar(.hidden, for: .navigationBar)
            #endif
        }
        .preferredColorScheme(.dark)
        #if os(tvOS)
        .onExitCommand(perform: onDismiss)
        #endif
        // With a controller, up and down jump to the top and the end of the
        // page, and every button closes it.
        .onGamepadCommand { command in
            switch command {
            case .moveUp: withAnimation { scrollPosition.scrollTo(edge: .top) }
            case .moveDown: withAnimation { scrollPosition.scrollTo(edge: .bottom) }
            case .activate, .back, .menu: onDismiss()
            case .moveLeft, .moveRight: break
            }
        }
    }

    private var currentMatchCard: some View {
        infoSection(title: "Current Match") {
            VStack(alignment: .leading, spacing: 12) {
                statRow(title: "Score", value: "\(gameState.playerScore)-\(gameState.opponentScore)")
                statRow(title: "Longest Rally", value: "\(gameState.currentMatchStats.longestRally)")
                statRow(title: "Speed Boosts", value: "\(gameState.currentMatchStats.speedBoostsTriggered)")
                statRow(title: "Power-Ups", value: "\(gameState.currentMatchStats.powerUpsCollected)")
                if let timer = gameState.formattedTimer {
                    statRow(title: "Clock", value: timer)
                }
            }
        }
    }

    private var lifetimeBreakdownCard: some View {
        infoSection(title: "Lifetime Stats") {
            VStack(alignment: .leading, spacing: 12) {
                statRow(title: "Wins", value: "\(gameState.lifetimeStats.wins)")
                statRow(title: "Losses", value: "\(gameState.lifetimeStats.losses)")
                statRow(title: "Total Hits", value: "\(gameState.lifetimeStats.totalHits)")
                statRow(title: "Power-Ups Collected", value: "\(gameState.lifetimeStats.totalPowerUpsCollected)")
                statRow(title: "Favorite Mode", value: gameState.lifetimeStats.favoriteMode.title)
                statRow(Text(.statsEndlessBest), value: "\(gameState.lifetimeStats.bestEndlessRun)")
            }
        }
    }

    private var achievementsCard: some View {
        infoSection(title: "Achievements") {
            VStack(alignment: .leading, spacing: 10) {
                ForEach(AchievementID.allCases) { achievement in
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: gameState.achievements.contains(achievement) ? "checkmark.seal.fill" : "seal")
                            .foregroundStyle(gameState.achievements.contains(achievement) ? .cyan : .secondary)
                            .frame(width: StatsLayout.achievementIconWidth)

                        VStack(alignment: .leading, spacing: 3) {
                            Text(achievement.title)
                                .font(.headline)
                            Text(achievement.detail)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }

                        Spacer()
                    }
                    .padding(.vertical, 2)
                }
            }
        }
    }

    private var leaderboardCard: some View {
        infoSection(title: "Local Leaderboard") {
            VStack(alignment: .leading, spacing: 12) {
                // Enumerating the trimmed slice gives the UI a simple 1-based
                // rank label without changing the underlying leaderboard data.
                ForEach(Array(gameState.leaderboard.prefix(5).enumerated()), id: \.element.id) { index, entry in
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text("#\(index + 1)")
                                .font(.headline.monospacedDigit())
                                .foregroundStyle(.cyan)
                            Text(entry.mode.displayName(for: entry.winner))
                                .font(.headline)
                            Spacer()
                            Text(entry.mode.title)
                                .foregroundStyle(.secondary)
                        }

                        Text(entry.summary)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)

                        Text(entry.date.formatted(date: .abbreviated, time: .shortened))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    if index < min(gameState.leaderboard.count, 5) - 1 {
                        Divider()
                    }
                }
            }
        }
    }

    private var emptyStateCard: some View {
        infoSection(title: "No Match History Yet") {
            VStack(alignment: .leading, spacing: 10) {
                Text("The stats screen will start filling up after your first finished match.")
                    .foregroundStyle(.secondary)

                Label("Complete a match to save it to the local leaderboard", systemImage: "list.number")
                Label(
                    "Unlock achievements by reaching longer rallies and different rule combinations",
                    systemImage: "sparkles"
                )
                Label("Use the replay button after a point to review highlights", systemImage: "gobackward")
            }
            .font(.subheadline)
        }
    }

    private var currentSetupCard: some View {
        infoSection(title: "Current Setup") {
            VStack(alignment: .leading, spacing: 12) {
                statRow(title: "Theme", value: gameState.visualTheme.title)
                statRow(title: "Target Score", value: "\(gameState.maxScore)")
                statRow(title: "Match Duration", value: gameState.matchDuration.title)
                statRow(title: "Difficulty", value: gameState.difficulty.title)
                statRow(title: "AI Style", value: gameState.aiStyle.title)
                statRow(
                    title: "Speed Boosts",
                    value: gameState.isSpeedBoostEnabled ? String(localized: "On") : String(localized: "Off")
                )
                statRow(
                    title: "Power-Ups",
                    value: gameState.enabledPowerUps.isEmpty
                        ? String(localized: "Off")
                        : String(localized: "\(gameState.enabledPowerUps.count) active")
                )
            }
        }
    }

    /// Reusable builder helpers below keep the stats dashboard's cards, rows,
    /// and tags styled consistently across very different data sections.
    private func summaryCard(title: LocalizedStringKey, value: String, symbol: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(title, systemImage: symbol)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.retroBodyText)

            Text(value)
                .font(.system(.title, design: .rounded, weight: .bold))
                .foregroundStyle(.white)
                .monospacedDigit()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(RetroCardBackground(colors: [.white.opacity(0.14), .white.opacity(0.08)]))
    }

    private func infoSection<Content: View>(
        title: LocalizedStringKey,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(title)
                .font(.title3.bold())
                .foregroundStyle(.white)

            content()
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RetroCardBackground(colors: [.white.opacity(0.1), .black.opacity(0.18)]))
    }

    private func statRow(title: LocalizedStringKey, value: String) -> some View {
        statRow(Text(title), value: value)
    }

    private func statRow(_ title: Text, value: String) -> some View {
        HStack(alignment: .firstTextBaseline) {
            title
                .foregroundStyle(.primary)
            Spacer()
            Text(value)
                .font(.body.monospacedDigit())
                .foregroundStyle(.secondary)
        }
    }

}

#Preview {
    StatsView(gameState: GameState()) { }
}
