// ControlsHintKindTests.swift
//
// Checks which controls the hint below the court names.

import Testing
@testable import PingPongRetro

struct ControlsHintKindTests {
    @Test(arguments: [false, true])
    func withoutAControllerTheHintNamesKeysOrTouch(isTwoPlayers: Bool) {
        #expect(ControlsHintKind.kind(isTwoPlayers: isTwoPlayers, controllerCount: 0) == .builtIn)
    }

    @Test(arguments: [1, 2, 3])
    func aOnePlayerMatchNamesTheControllerHoweverManyAreConnected(count: Int) {
        #expect(ControlsHintKind.kind(isTwoPlayers: false, controllerCount: count) == .controller)
    }

    @Test func oneControllerInATwoPlayerMatchSharesWithKeysOrTouch() {
        #expect(ControlsHintKind.kind(isTwoPlayers: true, controllerCount: 1) == .controllerAndBuiltIn)
    }

    @Test(arguments: [2, 3])
    func twoControllersInATwoPlayerMatchEachGetAPaddle(count: Int) {
        #expect(ControlsHintKind.kind(isTwoPlayers: true, controllerCount: count) == .twoControllers)
    }
}
