// GamePhaseTests.swift
//
// Checks the convenience checks on the game phase.

import Testing
@testable import PingPongRetro

struct GamePhaseTests {
    @Test func onlyTheWinnerPhaseCountsAsWinner() {
        #expect(GamePhase.winner(.playerOne).isWinner)
        #expect(GamePhase.winner(.playerTwo).isWinner)
        #expect(!GamePhase.playing.isWinner)
        #expect(!GamePhase.paused.isWinner)
        #expect(!GamePhase.modeSelection.isWinner)
    }
}
