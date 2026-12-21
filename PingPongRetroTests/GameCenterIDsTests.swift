//
//  GameCenterIDsTests.swift
//  PingPongRetroTests
//
//  The Game Center identifiers and the scores sent to the leaderboards.
//

import Testing
@testable import PingPongRetro

struct GameCenterIDsTests {
    @Test func achievementsUseTheirSavedNames() {
        #expect(GameCenterIDs.achievement(.firstVictory) == "pingpongretro.achievement.firstVictory")
        // Rally Master is saved under its original name.
        #expect(GameCenterIDs.achievement(.longRally) == "pingpongretro.achievement.rallyMaster")
    }

    @Test func everyAchievementHasItsOwnIdentifier() {
        let identifiers = Set(AchievementID.allCases.map(GameCenterIDs.achievement))
        #expect(identifiers.count == AchievementID.allCases.count)
    }

    @Test func emptyProgressSendsNoScores() {
        #expect(GameCenterIDs.scores(for: PlayerProgress()).isEmpty)
    }

    @Test func recordsGoToTheirLeaderboards() {
        var progress = PlayerProgress()
        progress.lifetimeStats.bestEndlessRun = 31
        progress.lifetimeStats.wins = 4

        #expect(GameCenterIDs.scores(for: progress) == [
            GameCenterIDs.Score(leaderboardID: GameCenterIDs.endlessLeaderboard, value: 31),
            GameCenterIDs.Score(leaderboardID: GameCenterIDs.winsLeaderboard, value: 4)
        ])
    }
}
