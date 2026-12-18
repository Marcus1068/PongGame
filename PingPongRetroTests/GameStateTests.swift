//
//  GameStateTests.swift
//  PingPongRetroTests
//
//  Unit tests for match flow, scoring, overtime, statistics, achievements,
//  and persistence in `GameState`.
//

import Foundation
import Testing
@testable import PingPongRetro

@MainActor
struct GameStateTests {
    // MARK: - Match flow

    @Test func startsInLoadingAndMovesToModeSelection() {
        let (state, _) = TestStates.state()
        #expect(state.gamePhase == .loading)
        #expect(!state.hasStarted)

        state.completeLoading()
        #expect(state.gamePhase == .modeSelection)
        #expect(!state.hasStarted)
    }

    @Test func startMatchResetsTransientState() {
        let state = TestStates.match()
        state.registerPoint(for: .playerOne)
        state.registerHit()
        state.setActivePowerUp(.slowMotion)

        state.startMatch(mode: .twoPlayers)

        #expect(state.gameMode == .twoPlayers)
        #expect(state.playerScore == 0)
        #expect(state.opponentScore == 0)
        #expect(state.winningSide == nil)
        #expect(state.activePowerUp == nil)
        #expect(state.currentMatchStats.totalHits == 0)
        #expect(state.gamePhase == .playing)
        #expect(state.isGameActive)
    }

    @Test func resetToMenuClearsMatchAndReturnsToModeSelection() {
        let state = TestStates.match()
        state.registerPoint(for: .playerTwo)

        state.resetToMenu()

        #expect(state.gamePhase == .modeSelection)
        #expect(state.playerScore == 0)
        #expect(state.opponentScore == 0)
        #expect(!state.canReplayLastPoint)
    }

    @Test func pauseAndResumeOnlyAffectTheRightPhases() {
        let state = TestStates.match()

        state.pauseGame()
        #expect(state.isPaused)
        state.pauseGame()
        #expect(state.isPaused)

        state.resumeGame()
        #expect(state.gamePhase == .playing)
        state.resumeGame()
        #expect(state.gamePhase == .playing)

        state.togglePause()
        #expect(state.isPaused)
        state.togglePause()
        #expect(state.gamePhase == .playing)
    }

    @Test func pauseIsIgnoredOutsideActivePlay() {
        let (state, _) = TestStates.state()
        state.completeLoading()

        state.pauseGame()
        state.togglePause()

        #expect(state.gamePhase == .modeSelection)
    }

    // MARK: - Scoring

    @Test func pointsAccumulateWithoutEndingTheMatchBelowTarget() {
        let state = TestStates.match(maxScore: 3)
        state.registerPoint(for: .playerOne)
        state.registerPoint(for: .playerTwo)
        state.registerPoint(for: .playerOne)

        #expect(state.playerScore == 2)
        #expect(state.opponentScore == 1)
        #expect(state.gamePhase == .playing)
    }

    @Test func playerOneWinsAtTargetScore() {
        let state = TestStates.match(maxScore: 2)
        state.registerPoint(for: .playerOne)
        state.registerPoint(for: .playerOne)

        #expect(state.gamePhase == .winner(.playerOne))
        #expect(state.winningSide == .playerOne)
        #expect(state.winnerText == GameMode.onePlayer.displayName(for: .playerOne))
        #expect(!state.isGameActive)
    }

    @Test func playerTwoWinsAtTargetScore() {
        let state = TestStates.match(mode: .twoPlayers, maxScore: 2)
        state.registerPoint(for: .playerTwo)
        state.registerPoint(for: .playerTwo)

        #expect(state.gamePhase == .winner(.playerTwo))
        #expect(state.winnerText == GameMode.twoPlayers.displayName(for: .playerTwo))
    }

    // MARK: - Timer and overtime

    @Test func timerFormatsMinutesAndSeconds() {
        let state = TestStates.match(duration: .oneMinute)
        #expect(state.formattedTimer == "1:00")

        state.updateRemainingMatchTime(elapsed: 14.5)
        #expect(state.formattedTimer == "0:45")
    }

    @Test func scoreOnlyMatchesHaveNoTimer() {
        let state = TestStates.match(duration: .scoreOnly)
        #expect(state.remainingMatchTime == nil)
        #expect(state.formattedTimer == nil)
    }

    @Test func timerDoesNotAdvanceWhilePaused() {
        let state = TestStates.match(duration: .oneMinute)
        state.pauseGame()

        state.updateRemainingMatchTime(elapsed: 10)

        #expect(state.remainingMatchTime == 60)
    }

    @Test func expiredTimeAwardsTheLeader() {
        let state = TestStates.match(maxScore: 10, duration: .oneMinute)
        state.registerPoint(for: .playerTwo)

        state.updateRemainingMatchTime(elapsed: 60)

        #expect(state.gamePhase == .winner(.playerTwo))
    }

    @Test func expiredTimeWhileTiedStartsSuddenDeath() {
        let state = TestStates.match(maxScore: 10, duration: .oneMinute)
        state.registerPoint(for: .playerOne)
        state.registerPoint(for: .playerTwo)

        state.updateRemainingMatchTime(elapsed: 60)

        #expect(state.gamePhase == .playing)
        #expect(state.currentMatchStats.reachedOvertime)
        #expect(state.formattedTimer == "OT")
    }

    @Test func nextPointEndsMatchInOvertime() {
        let state = TestStates.match(maxScore: 10, duration: .oneMinute)
        state.updateRemainingMatchTime(elapsed: 60)
        #expect(state.currentMatchStats.reachedOvertime)

        state.registerPoint(for: .playerTwo)

        #expect(state.gamePhase == .winner(.playerTwo))
    }

    @Test func playTimeAccumulatesOnlyWhilePlaying() {
        let state = TestStates.match()
        state.registerPlayTime(1.5)
        state.pauseGame()
        state.registerPlayTime(30)
        state.resumeGame()
        state.registerPlayTime(0.5)

        #expect(state.currentMatchStats.matchDurationPlayed == 2)
    }

    // MARK: - Replay

    @Test func replayRequiresAvailability() {
        let state = TestStates.match()

        state.beginReplay()
        #expect(state.gamePhase == .playing)

        state.storeReplayAvailability(true)
        state.beginReplay()
        #expect(state.gamePhase == .replaying)
        #expect(state.currentMatchStats.replayCount == 1)
        #expect(state.lifetimeStats.totalReplaysViewed == 1)
    }

    @Test func endReplayRestoresRequestedPhase() {
        let state = TestStates.match()
        state.storeReplayAvailability(true)
        state.beginReplay()

        state.endReplay(returningToPaused: true)
        #expect(state.isPaused)

        state.beginReplay()
        state.endReplay(returningToPaused: false)
        #expect(state.gamePhase == .playing)
    }

    // MARK: - Match statistics

    @Test func longestRallyKeepsTheMaximum() {
        let state = TestStates.match()
        state.registerRallyLength(4)
        state.registerRallyLength(9)
        state.registerRallyLength(6)

        #expect(state.currentMatchStats.longestRally == 9)
    }

    @Test func hitsAndSpeedBoostsAreCounted() {
        let state = TestStates.match()
        state.registerHit()
        state.registerHit()
        state.registerSpeedBoost()

        #expect(state.currentMatchStats.totalHits == 2)
        #expect(state.currentMatchStats.speedBoostsTriggered == 1)
    }

    @Test func onlyPlayerOnePowerUpPickupsAreCredited() {
        let state = TestStates.match()

        state.registerPowerUpCollected(.slowMotion, collectedBy: .playerTwo)
        #expect(state.currentMatchStats.powerUpsCollected == 0)
        #expect(state.lifetimeStats.totalPowerUpsCollected == 0)

        state.registerPowerUpCollected(.slowMotion, collectedBy: .playerOne)
        #expect(state.currentMatchStats.powerUpsCollected == 1)
        #expect(state.lifetimeStats.totalPowerUpsCollected == 1)
    }

    // MARK: - Leaderboard

    @Test func leaderboardRecordsNewestFirstWithScoreLine() {
        let state = TestStates.match(maxScore: 2)
        state.registerPoint(for: .playerTwo)
        state.registerPoint(for: .playerOne)
        state.registerPoint(for: .playerOne)

        let entry = state.leaderboard.first
        #expect(entry?.scoreLine == "2-1")
        #expect(entry?.winner == .playerOne)
        #expect(entry?.mode == .onePlayer)
    }

    @Test func leaderboardIsCappedAtItsLimit() {
        let state = TestStates.match(maxScore: 1)
        for _ in 0..<(GameConfig.leaderboardLimit + 3) {
            state.startMatch(mode: .onePlayer)
            state.registerPoint(for: .playerOne)
        }

        #expect(state.leaderboard.count == GameConfig.leaderboardLimit)
    }
}
