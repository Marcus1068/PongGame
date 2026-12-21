// ModeSelectionParts.swift
//
// Building blocks of the mode-selection screen. `ModeSelectionOverlay` arranges
// them vertically when there is room, and side by side on short displays such
// as a landscape iPhone or the outer display of a dual-screen iPhone.
import SwiftUI
import TipKit

/// Game title with the tagline and a shortcut to the settings.
struct ModeSelectionHeader: View {
    let onShowOptions: () -> Void

    /// Gap between tagline and Settings. Apple TV enlarges the focused
    /// button, so it needs more room to keep clear of the tagline.
    #if os(tvOS)
    private static let buttonGap: CGFloat = 32
    #else
    private static let buttonGap: CGFloat = 12
    #endif

    var body: some View {
        VStack(spacing: 8) {
            Text("PingPong Retro")
                .font(.system(.largeTitle, design: .rounded, weight: .bold))
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .foregroundStyle(
                    LinearGradient(colors: [.cyan, .purple], startPoint: .leading, endPoint: .trailing)
                )

            // Tagline and button share a line when it is wide enough;
            // otherwise the button moves below so the tagline is not squeezed.
            ViewThatFits(in: .horizontal) {
                HStack(spacing: Self.buttonGap) {
                    ModeSelectionTagline()
                    StartScreenSmallButtons(onShowOptions: onShowOptions)
                }
                VStack(spacing: 10) {
                    ModeSelectionTagline()
                    StartScreenSmallButtons(onShowOptions: onShowOptions)
                }
            }
        }
        #if os(tvOS)
        // Settings sits off to the right, above the gap between the cards.
        // A full-width focus section lets up from either card reach it.
        .frame(maxWidth: .infinity)
        .focusSection()
        #endif
    }
}

/// The start screen's invitation line.
struct ModeSelectionTagline: View {
    var body: some View {
        Text("Pick a mode and jump in")
            .font(.title3)
            .multilineTextAlignment(.center)
            // Wrap onto a second line instead of being cut off when the
            // column is narrow, as on the outer display of a dual-screen iPhone.
            .fixedSize(horizontal: false, vertical: true)
            .foregroundStyle(.white.opacity(0.72))
    }
}

/// Small card button that opens the settings from the start screen.
struct SettingsCardButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            SmallCardLabel(title: "Settings", systemImage: "gearshape.fill", accentColors: [.cyan, .purple])
        }
        // Presses like the mode cards; on Apple TV the custom style also
        // keeps the system platter from covering the label.
        .buttonStyle(PressScaleButtonStyle())
        // The card lights up on its own when the controller selects it.
        .gamepadTarget(StartScreenTarget.settings)
    }
}

/// A snapshot of the current rules so players can confirm their setup before
/// committing to a new match.
struct MatchRulesSummary: View {
    var gameState: GameState

    var body: some View {
        // Flush rows on the same glass panel as the mode cards.
        VStack(alignment: .leading, spacing: 6) {
            MatchRuleRow(
                text: gameState.isWinByTwoEnabled
                    ? String(localized: .rulesFirstToWinByTwo(gameState.maxScore))
                    : String(localized: "First to \(gameState.maxScore)"),
                systemImage: "target"
            )
            MatchRuleRow(text: gameState.matchDuration.title, systemImage: "timer")
            MatchRuleRow(text: String(localized: "AI: \(gameState.aiStyle.title)"), systemImage: "brain")
            MatchRuleRow(
                text: gameState.isSpeedBoostEnabled
                    ? String(localized: "Speed boosts enabled")
                    : String(localized: "Speed boosts disabled"),
                systemImage: "bolt"
            )
        }
        .font(.subheadline)
        .fixedSize()
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(GameModeCardBackground(accentColors: [.cyan, .purple], cornerRadius: 16))
    }
}

/// The 1 Player, 2 Players and Endless cards, all the same size, with room
/// for the fold between them.
struct ModeCardRow: View {
    var gameState: GameState
    /// Which card has focus, so the screen can pick the one that starts focused.
    var focusedMode: FocusState<GameMode?>.Binding

    @Environment(\.screenReservations) private var reservations
    @Environment(\.startScreenTip) private var startScreenTip

    var body: some View {
        if reservations.fold != nil {
            // Each match card sits on its own half of a folded display; Endless
            // goes below 1 Player, so it stays clear of the fold too.
            HStack(alignment: .top, spacing: reservations.foldWidth) {
                VStack(spacing: 14) {
                    onePlayerCard(.tall)
                    endlessCard(.tall)
                }
                .fixedSize(horizontal: false, vertical: true)
                // Keeps 2 Players the size of 1 Player rather than the column.
                twoPlayerCard(.tall)
                    .fixedSize(horizontal: false, vertical: true)
            }
        } else {
            // Side by side when all cards fit their titles, otherwise stacked
            // in a compact style so no title gets cut off.
            ViewThatFits(in: .horizontal) {
                HStack(spacing: Self.sideBySideSpacing) {
                    onePlayerCard(.tall)
                    twoPlayerCard(.tall)
                    endlessCard(.tall)
                }
                // All three cards get the height of the tallest.
                .fixedSize(horizontal: false, vertical: true)
                VStack(spacing: 14) {
                    onePlayerCard(.compact)
                    twoPlayerCard(.compact)
                    endlessCard(.compact)
                }
                .fixedSize(horizontal: false, vertical: true)
            }
            // On a big display, such as a full-screen Mac, the cards stay a
            // comfortable size in the middle instead of spanning the screen.
            .frame(maxWidth: Self.maximumRowWidth)
        }
    }

    /// The widest the row of cards gets.
    #if os(tvOS)
    private static let maximumRowWidth: CGFloat = 1300
    #else
    private static let maximumRowWidth: CGFloat = 900
    #endif

    /// Gap between side-by-side cards. Apple TV enlarges the focused card, so
    /// it needs a wider gap to keep the cards from touching.
    #if os(tvOS)
    private static let sideBySideSpacing: CGFloat = 60
    #else
    private static let sideBySideSpacing: CGFloat = 20
    #endif

    private func onePlayerCard(_ style: GameModeCard.Style) -> some View {
        GameModeCard(
            icon: GameMode.onePlayer.symbolName,
            title: "1 Player",
            subtitle: "vs Computer",
            accentColors: [.cyan, .blue],
            style: style
        ) {
            start(.onePlayer)
        }
        .focused(focusedMode, equals: .onePlayer)
        .gamepadTarget(StartScreenTarget.mode(.onePlayer))
        .popoverTip(startScreenTip.tip, action: startScreenTip.onAction)
        #if os(tvOS)
        .tipViewStyle(TVTipViewStyle())
        #endif
    }

    private func twoPlayerCard(_ style: GameModeCard.Style) -> some View {
        GameModeCard(
            icon: GameMode.twoPlayers.symbolName,
            title: "2 Players",
            subtitle: "Local Multiplayer",
            accentColors: [.purple, .pink],
            style: style
        ) {
            start(.twoPlayers)
        }
        .focused(focusedMode, equals: .twoPlayers)
        .gamepadTarget(StartScreenTarget.mode(.twoPlayers))
    }

    private func endlessCard(_ style: GameModeCard.Style) -> some View {
        GameModeCard(
            icon: GameMode.endless.symbolName,
            title: .modeEndlessTitle,
            subtitle: .modeEndlessSubtitle,
            // Warm colors set the practice mode apart from the match cards.
            accentColors: [.orange, .pink],
            style: style
        ) {
            start(.endless)
        }
        .focused(focusedMode, equals: .endless)
        .gamepadTarget(StartScreenTarget.mode(.endless))
    }

    private func start(_ mode: GameMode) {
        withAnimation(.easeIn(duration: 0.25)) {
            gameState.startMatch(mode: mode)
        }
    }
}

/// Arranges the mode-selection parts either in one column or in two.
struct ModeSelectionContent: View {
    /// How the parts are arranged.
    enum Arrangement {
        /// Everything in one centered column, for tall displays.
        case stacked
        /// Title and rules on the leading side, cards on the trailing side.
        case sideBySide
    }

    var gameState: GameState
    let arrangement: Arrangement
    let onShowOptions: () -> Void

    @Environment(\.screenReservations) private var reservations
    @FocusState private var focusedMode: GameMode?

    var body: some View {
        Group {
            switch arrangement {
            case .stacked:
                VStack(spacing: 28) {
                    ModeSelectionHeader(onShowOptions: onShowOptions)
                    MatchRulesSummary(gameState: gameState)
                    ModeCardRow(gameState: gameState, focusedMode: $focusedMode)
                }
            case .sideBySide:
                HStack(spacing: max(40, reservations.foldWidth)) {
                    VStack(spacing: 24) {
                        ModeSelectionHeader(onShowOptions: onShowOptions)
                        MatchRulesSummary(gameState: gameState)
                    }
                    .frame(maxWidth: .infinity)

                    ModeCardRow(gameState: gameState, focusedMode: $focusedMode)
                        .frame(maxWidth: .infinity)
                }
            }
        }
        #if os(tvOS)
        // The remote has no pointer, so start on the most common choice and
        // one click starts a match. The loading screen before this one has
        // nothing to focus, so tvOS wouldn't pick a default until the first
        // remote input; setting the focus on appear shows it right away.
        .defaultFocus($focusedMode, .onePlayer)
        .onAppear { focusedMode = .onePlayer }
        #endif
    }
}
