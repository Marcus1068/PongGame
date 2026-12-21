//
//  ControllerRumbleTests.swift
//  PingPongRetroTests
//
//  Which controllers vibrate for which side, and how the vibrations differ.
//

import Testing
@testable import PingPongRetro

struct ControllerRumbleTests {
    @Test func everyControllerPlaysForTheSinglePlayer() {
        #expect(ControllerRumbleTargets.indices(for: .playerOne, isTwoPlayers: false, controllerCount: 2) == [0, 1])
    }

    @Test func computerHitsDoNotVibrate() {
        #expect(ControllerRumbleTargets.indices(for: .playerTwo, isTwoPlayers: false, controllerCount: 2).isEmpty)
    }

    @Test func eventsForEveryoneReachAllPlayingControllers() {
        #expect(ControllerRumbleTargets.indices(for: nil, isTwoPlayers: false, controllerCount: 3) == [0, 1, 2])
        #expect(ControllerRumbleTargets.indices(for: nil, isTwoPlayers: true, controllerCount: 3) == [0, 1])
    }

    @Test func twoPlayersEachFeelOnlyTheirOwnSide() {
        #expect(ControllerRumbleTargets.indices(for: .playerOne, isTwoPlayers: true, controllerCount: 2) == [0])
        #expect(ControllerRumbleTargets.indices(for: .playerTwo, isTwoPlayers: true, controllerCount: 2) == [1])
    }

    @Test func playerTwoWithoutAControllerFeelsNothing() {
        #expect(ControllerRumbleTargets.indices(for: .playerTwo, isTwoPlayers: true, controllerCount: 1).isEmpty)
    }

    @Test func noControllersMeansNoTargets() {
        #expect(ControllerRumbleTargets.indices(for: nil, isTwoPlayers: false, controllerCount: 0).isEmpty)
    }

    @Test func wallBouncesAreGentlerThanHits() {
        #expect(ControllerRumbleEvent.wallBounce.intensity < ControllerRumbleEvent.paddleHit.intensity)
    }

    @Test func boostsAndLostPointsLastLongerThanATap() {
        #expect(ControllerRumbleEvent.paddleHit.duration == 0)
        #expect(ControllerRumbleEvent.speedBoost.duration > 0)
        #expect(ControllerRumbleEvent.pointLost.duration > ControllerRumbleEvent.speedBoost.duration)
    }

    @Test func sidesFaceEachOther() {
        #expect(WinnerSide.playerOne.opponent == .playerTwo)
        #expect(WinnerSide.playerTwo.opponent == .playerOne)
    }
}
