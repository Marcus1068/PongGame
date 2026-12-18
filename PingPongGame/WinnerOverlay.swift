// WinnerOverlay.swift
//
// This overlay appears after a match ends to celebrate the winner, summarize
// the final result, and offer post-match actions such as replaying or viewing
// stats. It also synthesizes a short celebratory audio clip on the fly instead
// of depending on a bundled sound asset.
import SwiftUI
import AVFoundation

/// End-of-match presentation that announces the winner and offers next-step actions.
struct WinnerOverlay: View {
    let winner: WinnerSide
    var gameState: GameState
    let onReplay: () -> Void
    let onShowStats: () -> Void

    @State private var cheerEngine: AVAudioEngine?
    @State private var cheerPlayer = AVAudioPlayerNode()
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.screenReservations) private var reservations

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
        .onAppear { playCrowdCheer() }
        .onDisappear(perform: stopCrowdCheer)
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

    /// Plays a brief one-shot celebration made from synthesized crowd noise
    /// plus a simple fanfare melody.
    private func playCrowdCheer() {
        guard gameState.isSoundEnabled,
              let cheer = CrowdCheer.makeBuffer(volume: Float(gameState.soundVolume)) else { return }

        let engine = AVAudioEngine()
        engine.attach(cheerPlayer)
        engine.connect(cheerPlayer, to: engine.mainMixerNode, format: cheer.format)

        do {
            try engine.start()
            cheerPlayer.play()
            cheerPlayer.scheduleBuffer(cheer.buffer, at: nil, completionHandler: nil)
            cheerEngine = engine
        } catch {
            stopCrowdCheer()
        }
    }

    /// Stops and releases the transient cheer audio graph when the overlay leaves the screen.
    private func stopCrowdCheer() {
        cheerPlayer.stop()
        cheerEngine?.stop()
        cheerEngine = nil
    }
}
