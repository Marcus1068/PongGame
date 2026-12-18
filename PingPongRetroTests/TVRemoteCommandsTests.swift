// TVRemoteCommandsTests.swift
//
// Checks what the Siri Remote's Back and Play/Pause buttons do in each phase.

import Testing
@testable import PingPongRetro

@MainActor
struct TVRemoteCommandsTests {
    @Test func backPausesAndResumesAMatch() {
        let state = TestStates.match()
        TVRemoteCommands.exitAction(for: state)?()
        #expect(state.gamePhase == .paused)
        TVRemoteCommands.exitAction(for: state)?()
        #expect(state.gamePhase == .playing)
    }

    @Test func backOnTheStartScreenIsLeftToTheSystem() {
        let (state, _) = TestStates.state()
        state.completeLoading()
        let hasExitAction = TVRemoteCommands.exitAction(for: state) != nil
        let hasPlayPauseAction = TVRemoteCommands.playPauseAction(for: state) != nil
        #expect(state.gamePhase == .modeSelection)
        #expect(!hasExitAction)
        #expect(!hasPlayPauseAction)
    }

    @Test func backOnTheWinnerScreenReturnsToTheMenu() {
        let state = TestStates.match(maxScore: 1)
        state.registerPoint(for: .playerOne)
        #expect(state.gamePhase == .winner(.playerOne))
        TVRemoteCommands.exitAction(for: state)?()
        #expect(state.gamePhase == .modeSelection)
    }

    @Test func playPauseTogglesARunningMatch() {
        let state = TestStates.match()
        TVRemoteCommands.playPauseAction(for: state)?()
        #expect(state.gamePhase == .paused)
    }
}
