// ReviewRequestModifier.swift
//
// Asks for an App Store rating from the result screen after a win or a new
// Endless record, when `ReviewPrompt` allows it. Apple TV has no rating
// request, so there it does nothing.

import SwiftUI
#if !os(tvOS)
import StoreKit
#endif

/// Requests a rating a moment after the result screen appears.
struct ReviewRequestModifier: ViewModifier {
    let winner: WinnerSide
    var gameState: GameState

    #if !os(tvOS)
    @Environment(\.requestReview) private var requestReview
    #endif

    func body(content: Content) -> some View {
        content
            .task { await requestReviewIfFitting() }
    }

    private func requestReviewIfFitting() async {
        #if !os(tvOS)
        guard ReviewPrompt.isGoodMoment(
            mode: gameState.gameMode,
            winner: winner,
            endlessRun: gameState.lastEndlessRun
        ) else { return }
        let prompt = ReviewPrompt()
        let version = AppVersion.marketing
        let gamesPlayed = gameState.lifetimeStats.gamesPlayed
        guard prompt.shouldRequest(gamesPlayed: gamesPlayed, appVersion: version) else { return }

        // Leaving the result screen early cancels the wait, and the request.
        try? await Task.sleep(for: ReviewPrompt.delay)
        guard !Task.isCancelled else { return }
        prompt.recordRequest(appVersion: version)
        requestReview()
        #endif
    }
}

extension View {
    /// Asks for an App Store rating after a good moment, when it's allowed.
    func requestsReviewAfterGoodMoments(winner: WinnerSide, gameState: GameState) -> some View {
        modifier(ReviewRequestModifier(winner: winner, gameState: gameState))
    }
}
