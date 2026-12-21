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
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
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
                        case .up: scene.handleMoveCommand(CGVector(dx: 0, dy: 1))
                        case .down: scene.handleMoveCommand(CGVector(dx: 0, dy: -1))
                        case .left: scene.handleMoveCommand(CGVector(dx: -1, dy: 0))
                        case .right: scene.handleMoveCommand(CGVector(dx: 1, dy: 0))
                        @unknown default: break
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

            if gameState.gamePhase == .modeSelection {
                // The start screen sits on the running scene, so the court is
                // already visible behind it while the player picks a mode.
                ModeSelectionOverlay(gameState: gameState, onShowOptions: onShowOptions)
            }

            if showsHUD {
                GameHUDView(
                    gameState: gameState,
                    onReplay: replayLastPoint,
                    onShowStats: onShowStats,
                    onShowAbout: onShowAbout,
                    onShowOptions: onShowOptions
                )
                // Above the start and pause screens' dimmed backdrops, which
                // would otherwise catch taps meant for the toolbar; tvOS also
                // doesn't move focus to buttons another view covers.
                .zIndex(Self.hudLayer(for: gameState.gamePhase))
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
        .onChange(of: reduceMotion) { _, reduces in
            scene?.reducesMotion = reduces
        }
        // Speak points, overtime and the winner for VoiceOver.
        .onChange(of: gameState.announcement) { _, announcement in
            guard let announcement else { return }
            AccessibilityNotification.Announcement(announcement.text).post()
        }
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

    /// The toolbar's layer: above the start and pause screens, whose buttons
    /// it stays usable with, and in its usual place below the other overlays
    /// otherwise, so the winner screen still covers it.
    static func hudLayer(for phase: GamePhase) -> Double {
        switch phase {
        case .modeSelection, .paused: 1
        default: 0
        }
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

            ControlsHint(
                isTwoPlayers: gameState.gameMode == .twoPlayers,
                isFreeMovementEnabled: gameState.isFreeMovementEnabled,
                controllerCount: gamepad?.connectedCount ?? 0
            )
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
        newScene.reducesMotion = reduceMotion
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
