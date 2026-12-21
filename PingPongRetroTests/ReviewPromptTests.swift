//
//  ReviewPromptTests.swift
//  PingPongRetroTests
//
//  Tests for when the app may ask for an App Store rating.
//

import Foundation
import Testing
@testable import PingPongRetro

struct ReviewPromptTests {
    private func makePrompt() -> ReviewPrompt {
        let suite = UUID().uuidString
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        return ReviewPrompt(defaults: defaults)
    }

    @Test func onlyWinsAndRecordsAreGoodMoments() {
        #expect(ReviewPrompt.isGoodMoment(mode: .onePlayer, winner: .playerOne, endlessRun: nil))
        #expect(!ReviewPrompt.isGoodMoment(mode: .onePlayer, winner: .playerTwo, endlessRun: nil))
        #expect(!ReviewPrompt.isGoodMoment(mode: .twoPlayers, winner: .playerOne, endlessRun: nil))

        let record = EndlessRunResult(returns: 12, previousBest: 8)
        let shortRun = EndlessRunResult(returns: 5, previousBest: 8)
        #expect(ReviewPrompt.isGoodMoment(mode: .endless, winner: .playerTwo, endlessRun: record))
        #expect(!ReviewPrompt.isGoodMoment(mode: .endless, winner: .playerTwo, endlessRun: shortRun))
    }

    @Test func newPlayersAreNotAskedYet() {
        let prompt = makePrompt()
        #expect(!prompt.shouldRequest(gamesPlayed: ReviewPrompt.minimumGamesPlayed - 1, appVersion: "2.25"))
        #expect(prompt.shouldRequest(gamesPlayed: ReviewPrompt.minimumGamesPlayed, appVersion: "2.25"))
    }

    @Test func theSameVersionAsksOnlyOnce() {
        let prompt = makePrompt()
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        prompt.recordRequest(appVersion: "2.25", now: start)
        let muchLater = start.addingTimeInterval(400 * 24 * 60 * 60)
        #expect(!prompt.shouldRequest(gamesPlayed: 50, appVersion: "2.25", now: muchLater))
    }

    @Test func aNewVersionWaitsForTheGapSinceTheLastRequest() {
        let prompt = makePrompt()
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        prompt.recordRequest(appVersion: "2.25", now: start)
        let day: TimeInterval = 24 * 60 * 60
        let tooSoon = start.addingTimeInterval(Double(ReviewPrompt.minimumDaysBetweenRequests - 1) * day)
        let laterEnough = start.addingTimeInterval(Double(ReviewPrompt.minimumDaysBetweenRequests) * day)
        #expect(!prompt.shouldRequest(gamesPlayed: 50, appVersion: "2.26", now: tooSoon))
        #expect(prompt.shouldRequest(gamesPlayed: 50, appVersion: "2.26", now: laterEnough))
    }
}
