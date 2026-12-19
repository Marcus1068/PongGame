//
//  HUDLayerTests.swift
//  PingPongRetroTests
//
//  The toolbar must sit above the pause screen's backdrop, which resumes play
//  when tapped; otherwise a tap on Info or Settings while paused resumes the
//  match instead. The winner screen still covers the toolbar.
//

import Testing
@testable import PingPongRetro

@MainActor
struct HUDLayerTests {
    @Test func toolbarSitsAboveThePauseScreen() {
        #expect(PongGameView.hudLayer(for: .paused) > 0)
    }

    @Test(arguments: [GamePhase.modeSelection, .playing, .replaying, .winner(.playerOne), .winner(.playerTwo)])
    func toolbarKeepsItsUsualLayerOtherwise(phase: GamePhase) {
        #expect(PongGameView.hudLayer(for: phase) == 0)
    }
}
