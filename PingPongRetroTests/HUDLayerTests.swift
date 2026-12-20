//
//  HUDLayerTests.swift
//  PingPongRetroTests
//
//  The toolbar must sit above the start and pause screens' backdrops, which
//  otherwise catch taps meant for it: on the start screen Stats, About and
//  Settings did nothing, and while paused a tap resumed the match instead.
//  The winner screen still covers the toolbar.
//

import Testing
@testable import PingPongRetro

@MainActor
struct HUDLayerTests {
    @Test(arguments: [GamePhase.modeSelection, .paused])
    func toolbarSitsAboveTheStartAndPauseScreens(phase: GamePhase) {
        #expect(PongGameView.hudLayer(for: phase) > 0)
    }

    @Test(arguments: [GamePhase.playing, .replaying, .winner(.playerOne), .winner(.playerTwo)])
    func toolbarKeepsItsUsualLayerOtherwise(phase: GamePhase) {
        #expect(PongGameView.hudLayer(for: phase) == 0)
    }
}
