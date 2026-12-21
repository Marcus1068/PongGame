// WinnerOverlay.swift
//
// This overlay appears after a match ends to celebrate the winner, summarize
// the final result, and offer post-match actions such as replaying or viewing
// stats. It also plays a short jingle for how the match ended, synthesized on
// the fly instead of depending on a bundled sound asset.
import SwiftUI
import AVFoundation

/// End-of-match presentation that announces the winner and offers next-step actions.
struct WinnerOverlay: View {
    let winner: WinnerSide
    var gameState: GameState
    let onReplay: () -> Void
    let onShowStats: () -> Void

    @State private var jingleEngine: AVAudioEngine?
    @State private var jinglePlayer = AVAudioPlayerNode()
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.screenReservations) private var reservations
    @Environment(GamepadMenuInput.self) private var gamepad: GamepadMenuInput?
    /// The controller selection, once the player has moved it.
    @State private var gamepadSelection: WinnerTarget?

    var body: some View {
        ZStack {
            Color.black.opacity(0.82)
                .ignoresSafeArea()

            Group {
                if reservations.fold != nil {
                    // Keep the headline and the actions on their own halves so
                    // the fold does not cut through either.
                    content(.sideBySide)
                } else {
                    ViewThatFits(in: .vertical) {
                        content(.stacked)
                        content(.sideBySide)
                        ScrollView { content(.sideBySide) }
                    }
                }
            }
            .centeredOnDisplay(minimumMargin: 32)
            .padding(.vertical, 32)
        }
        .transition(reduceMotion ? .opacity : .opacity.combined(with: .scale))
        .onAppear { playJingle() }
        .onDisappear(perform: stopJingle)
        .requestsReviewAfterGoodMoments(winner: winner, gameState: gameState)
        .environment(\.gamepadSelection, shownSelection)
        .onGamepadCommand(perform: handle)
    }

    /// The highlighted button: Play Again until the player moves, and nothing
    /// without a controller.
    private var shownSelection: WinnerTarget? {
        guard gamepad?.isConnected == true else { return nil }
        let items = targets
        if let gamepadSelection, items.contains(gamepadSelection) { return gamepadSelection }
        return .playAgain
    }

    /// Directions move through the buttons in reading order, A presses the
    /// selected one, and B returns to the start screen.
    private func handle(_ command: GamepadMenuCommand) {
        let items = targets
        switch command {
        case .moveUp, .moveLeft:
            gamepadSelection = MenuNavigation.moved(from: shownSelection, by: -1, in: items)
        case .moveDown, .moveRight:
            gamepadSelection = MenuNavigation.moved(from: shownSelection, by: 1, in: items)
        case .activate:
            switch shownSelection ?? .playAgain {
            case .playAgain: playAgain()
            case .changeMode: withAnimation { gameState.resetToMenu() }
            case .stats: onShowStats()
            case .replay: onReplay()
            }
        case .back:
            withAnimation {
                gameState.resetToMenu()
            }
        case .menu:
            break
        }
    }

    /// The buttons a controller moves through, in reading order.
    private var targets: [WinnerTarget] {
        WinnerTarget.items(canReplay: gameState.canReplayLastPoint, isEndless: gameState.gameMode == .endless)
    }

    private func playAgain() {
        withAnimation {
            gameState.playAgain()
        }
    }

    private func content(_ arrangement: WinnerContent.Arrangement) -> WinnerContent {
        WinnerContent(
            winner: winner,
            gameState: gameState,
            arrangement: arrangement,
            onReplay: onReplay,
            onShowStats: onShowStats
        )
    }

    /// Plays the jingle for how the match ended: a fanfare with a cheering
    /// crowd for a win or an Endless record, a sad slide for a loss.
    private func playJingle() {
        let jingle = WinnerJingle.jingle(for: winner, mode: gameState.gameMode, endlessRun: gameState.lastEndlessRun)
        guard gameState.isSoundEnabled,
              let clip = JingleRenderer.makeBuffer(for: jingle, volume: Float(gameState.soundVolume)) else { return }

        let engine = AVAudioEngine()
        engine.attach(jinglePlayer)
        engine.connect(jinglePlayer, to: engine.mainMixerNode, format: clip.format)

        do {
            try engine.start()
            jinglePlayer.play()
            jinglePlayer.scheduleBuffer(clip.buffer, at: nil, completionHandler: nil)
            jingleEngine = engine
        } catch {
            stopJingle()
        }
    }

    /// Stops and releases the transient jingle audio graph when the overlay leaves the screen.
    private func stopJingle() {
        jinglePlayer.stop()
        jingleEngine?.stop()
        jingleEngine = nil
    }
}
