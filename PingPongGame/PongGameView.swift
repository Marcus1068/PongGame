// PongGameView.swift
//
// This view is the main gameplay screen for PingPong Retro. It owns the
// SpriteKit bridge that displays the live `PongScene`, then layers SwiftUI HUD
// elements and phase-specific overlays on top of it. `GameState` drives the
// visible scores, hints, and modal states shown here.
import SwiftUI
import SpriteKit

/// Hosts the active `PongScene` and all SwiftUI overlays that surround live play.
struct PongGameView: View {
    var gameState: GameState
    let onShowAbout: () -> Void
    let onShowOptions: () -> Void
    let onShowStats: () -> Void

    @State private var scene: PongScene?
    @Environment(GamepadMenuInput.self) private var gamepad: GamepadMenuInput?
    /// The controller selection on the pause screen, once the player has moved it.
    @State private var pauseSelection: PauseMenuTarget?
    #if os(tvOS)
    /// On Apple TV the court takes focus during play, so remote swipes and
    /// clicks don't move focus to, or trigger, any button.
    @FocusState private var isCourtFocused: Bool
    #endif

    var body: some View {
        ZStack {
            if let scene {
                SpriteView(scene: scene)
                    .ignoresSafeArea()
                    #if os(tvOS)
                    .focusable(gameState.gamePhase == .playing)
                    .focused($isCourtFocused)
                    .onMoveCommand { direction in
                        switch direction {
                        case .up: scene.handleMoveCommand(upward: true)
                        case .down: scene.handleMoveCommand(upward: false)
                        default: break
                        }
                    }
                    #endif
            }

            VStack(spacing: 12) {
                ScoreHeaderView(gameState: gameState)
                    .padding(.top, headerTopPadding)
                Spacer()
                footerOverlay
                    .inPrimaryArea()
                    // The winner screen has its own headline and buttons, so
                    // the highlight and controls hint would only show through
                    // its dimmed backdrop as clutter.
                    .opacity(gameState.gamePhase.isWinner ? 0 : 1)
            }
            .padding(.bottom)

            if showsHUD {
                GameHUDView(
                    gameState: gameState,
                    onReplay: replayLastPoint,
                    onShowStats: onShowStats,
                    onShowAbout: onShowAbout,
                    onShowOptions: onShowOptions
                )
                #if os(tvOS)
                // Above the pause screen's dimmed backdrop: tvOS doesn't move
                // focus to buttons that another view covers.
                .zIndex(1)
                #endif
            }

            if case let .winner(winner) = gameState.gamePhase {
                WinnerOverlay(winner: winner, gameState: gameState, onReplay: replayLastPoint, onShowStats: onShowStats)
            }

            if gameState.gamePhase == .paused {
                PauseOverlay(gameState: gameState)
            }
        }
        .environment(\.gamepadSelection, shownPauseSelection)
        .onGamepadCommand(perform: handleGamepadCommand)
        .onChange(of: gameState.gamePhase) { _, phase in
            // Each pause starts on Resume.
            if phase != .paused { pauseSelection = nil }
        }
        .onAppear(perform: setupScene)
        #if os(tvOS)
        .onChange(of: gameState.gamePhase, initial: true) { _, phase in
            isCourtFocused = phase == .playing
        }
        // Back pauses and resumes play and leaves the winner screen; on the
        // start screen it is left to the system, which returns to Home.
        .onExitCommand(perform: TVRemoteCommands.exitAction(for: gameState))
        .onPlayPauseCommand(perform: TVRemoteCommands.playPauseAction(for: gameState))
        #endif
    }

    /// On Apple TV the toolbar would compete with the court for focus, so it
    /// only appears while the match is paused.
    private var showsHUD: Bool {
        #if os(tvOS)
        gameState.gamePhase == .paused
        #else
        true
        #endif
    }

    /// The highlighted pause-screen item: Resume until the player moves, and
    /// nothing without a controller or outside the pause screen.
    private var shownPauseSelection: PauseMenuTarget? {
        guard gamepad?.isConnected == true, gameState.gamePhase == .paused else { return nil }
        return pauseSelection ?? .resume
    }

    /// Menu pauses and resumes play. While paused, the controller moves
    /// between Resume and the toolbar, and B resumes like closing a menu.
    private func handleGamepadCommand(_ command: GamepadMenuCommand) {
        switch gameState.gamePhase {
        case .playing:
            if command == .menu { gameState.pauseGame() }
        case .paused:
            switch command {
            case .moveUp, .moveDown, .moveLeft, .moveRight:
                pauseSelection = PauseMenuTarget.moved(
                    from: shownPauseSelection, by: command, canReplay: gameState.canReplayLastPoint
                )
            case .activate:
                perform(shownPauseSelection ?? .resume)
            case .back, .menu:
                perform(.resume)
            }
        default:
            break
        }
    }

    private func perform(_ target: PauseMenuTarget) {
        switch target {
        case .resume:
            withAnimation(.easeIn(duration: 0.15)) {
                gameState.resumeGame()
            }
        case .endMatch, .newMatch: withAnimation { gameState.resetToMenu() }
        case .replay: replayLastPoint()
        case .stats: onShowStats()
        case .about: onShowAbout()
        case .settings: onShowOptions()
        }
    }

    /// Shows contextual status text near the bottom, including rally
    /// highlights and platform-specific control hints.
    private var footerOverlay: some View {
        VStack(spacing: 10) {
            if let highlight = gameState.latestHighlightText {
                Text(highlight)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.85))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(.ultraThinMaterial.opacity(0.75), in: Capsule())
            }

            #if os(macOS)
            Text(
                gameState.gameMode == .twoPlayers
                    ? String(localized: "Player 1: W/S or ↑↓   •   Player 2: I/K   •   Space pauses")
                    : String(localized: "Use W/S or Arrow Keys to move   •   Space pauses")
            )
                .font(.caption)
                .foregroundStyle(.white.opacity(0.5))
            #elseif os(tvOS)
            // Fainter than elsewhere: it stays on screen for the whole match.
            Text(gameState.gameMode == .twoPlayers ? .tvControlsHintTwoPlayers : .tvControlsHint)
                .font(.caption)
                .foregroundStyle(.white.opacity(0.3))
            #else
            Text(
                gameState.gameMode == .twoPlayers
                    ? String(localized: "Left side controls Player 2   •   Right side controls Player 1")
                    : String(localized: "Touch and drag to move")
            )
                .font(.caption)
                .foregroundStyle(.white.opacity(0.5))
            #endif
        }
    }

    /// Offsets the score header far enough from the top edge to clear the HUD
    /// buttons and system safe areas on each platform.
    private var headerTopPadding: CGFloat {
        #if os(macOS)
        92
        #elseif os(tvOS)
        // The toolbar only shows while paused, below the scores, so the
        // header can sit right at the TV's safe area.
        0
        #else
        76
        #endif
    }

    /// Lazily creates the SpriteKit scene once so game simulation and replay
    /// state survive ordinary SwiftUI view refreshes.
    private func setupScene() {
        // Reusing the same scene avoids resetting the match whenever SwiftUI
        // recomputes this view hierarchy.
        guard scene == nil else { return }
        let newScene = PongScene(gameState: gameState)
        newScene.scaleMode = .resizeFill
        scene = newScene
    }

    /// Asks the existing SpriteKit scene to replay the saved last point.
    private func replayLastPoint() {
        scene?.startLastPointReplay()
    }
}

#Preview {
    PongGameView(gameState: GameState(), onShowAbout: { }, onShowOptions: { }, onShowStats: { })
}
