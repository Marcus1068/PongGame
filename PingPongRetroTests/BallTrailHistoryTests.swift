// BallTrailHistoryTests.swift
//
// Checks where the ball's afterimages are placed and how many show at
// different ball speeds.

import CoreGraphics
import Foundation
import Testing
@testable import PingPongRetro

struct BallTrailHistoryTests {
    @Test func emptyHistoryHasNoPositions() {
        let history = BallTrailHistory(maxAge: 0.2)
        #expect(history.position(ago: 0) == nil)
    }

    @Test func positionIsInterpolatedBetweenFrames() {
        var history = BallTrailHistory(maxAge: 0.2)
        history.record(CGPoint(x: 0, y: 0), at: 1.0)
        history.record(CGPoint(x: 100, y: 50), at: 1.1)
        let position = history.position(ago: 0.025)
        #expect(abs((position?.x ?? 0) - 75) < 0.001)
        #expect(abs((position?.y ?? 0) - 37.5) < 0.001)
    }

    @Test func noPositionBeforeTheHistoryStarts() {
        var history = BallTrailHistory(maxAge: 0.2)
        history.record(CGPoint(x: 10, y: 10), at: 1.0)
        history.record(CGPoint(x: 20, y: 10), at: 1.05)
        #expect(history.position(ago: 0.1) == nil)
    }

    @Test func oldSamplesAreDroppedButTheLimitStaysReachable() {
        var history = BallTrailHistory(maxAge: 0.1)
        for frame in 0...60 {
            history.record(CGPoint(x: CGFloat(frame), y: 0), at: Double(frame) / 60)
        }
        #expect(history.samples.count <= 8)
        #expect(history.position(ago: 0.1) != nil)
    }

    @Test func clearForgetsTheTrail() {
        var history = BallTrailHistory(maxAge: 0.2)
        history.record(.zero, at: 1.0)
        history.clear()
        #expect(history.samples.isEmpty)
        #expect(history.position(ago: 0) == nil)
    }

    @Test func serveSpeedShowsTheShortestTrail() {
        let range = GameConfig.ballTrailGhostCountRange
        #expect(BallTrailHistory.ghostCount(forSpeedRatio: 1) == range.lowerBound)
        #expect(BallTrailHistory.ghostCount(forSpeedRatio: 0.6) == range.lowerBound)
    }

    @Test func fastBallShowsTheLongestTrail() {
        let range = GameConfig.ballTrailGhostCountRange
        let fullLength = GameConfig.ballTrailFullLengthSpeedRatio
        #expect(BallTrailHistory.ghostCount(forSpeedRatio: fullLength) == range.upperBound)
        #expect(BallTrailHistory.ghostCount(forSpeedRatio: 5) == range.upperBound)
    }

    @Test func trailGrowsWithSpeed() {
        let slower = BallTrailHistory.ghostCount(forSpeedRatio: 1.3)
        let faster = BallTrailHistory.ghostCount(forSpeedRatio: 1.9)
        #expect(slower < faster)
    }

    @Test func afterimagesFadeTowardTheEnd() {
        let first = BallTrailHistory.fade(forGhost: 1, of: 4)
        let last = BallTrailHistory.fade(forGhost: 4, of: 4)
        #expect(abs(first - 0.8) < 0.0001)
        #expect(abs(last - 0.2) < 0.0001)
        #expect(BallTrailHistory.fade(forGhost: 1, of: 0) == 0)
    }

    @Test func trailKeepsItsColorBeforeTheFirstBoost() {
        #expect(BallTrailHistory.boostProgress(forRallyMultiplier: 1) == 0)
    }

    @Test func firstBoostAlreadyChangesTheTrailClearly() {
        let progress = BallTrailHistory.boostProgress(forRallyMultiplier: GameConfig.speedBoostStep)
        #expect(progress >= GameConfig.ballTrailFirstBoostProgress)
        #expect(progress < 1)
    }

    @Test func fastestRallyShowsTheFullBoostLook() {
        let progress = BallTrailHistory.boostProgress(forRallyMultiplier: GameConfig.maxRallySpeedMultiplier)
        #expect(abs(progress - 1) < 0.0001)
    }

    @Test func boostFlashStartsBrightAndGoesOut() {
        let duration = GameConfig.ballTrailFlashDuration
        #expect(BallTrailHistory.flashStrength(age: 0) == 1)
        #expect(abs(BallTrailHistory.flashStrength(age: duration / 2) - 0.75) < 0.0001)
        #expect(BallTrailHistory.flashStrength(age: duration) == 0)
        #expect(BallTrailHistory.flashStrength(age: -1) == 0)
    }

    @Test func boostColorDiffersFromTheServeColorInColorThemes() {
        for theme in VisualTheme.allCases where theme != .minimalMono {
            #expect(theme.ballTrailColor(boostProgress: 0) == theme.ballTrailColor)
            #expect(theme.ballTrailColor(boostProgress: 1) == theme.ballTrailBoostColor)
            #expect(theme.ballTrailBoostColor != theme.ballTrailColor)
        }
    }

    @Test func colorsMixHalfway() {
        let black = RGBColor(red: 0, green: 0, blue: 0)
        let white = RGBColor(red: 1, green: 1, blue: 1)
        #expect(black.mixed(with: white, by: 0.5) == RGBColor(red: 0.5, green: 0.5, blue: 0.5))
        #expect(black.mixed(with: white, by: 3) == white)
    }
}
