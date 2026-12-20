// PaddleZoneTests.swift
//
// Checks the range each paddle may use across the court, with and without free
// movement, and with a dual-screen iPhone's fold as the net.

import CoreGraphics
import Testing
@testable import PingPongRetro

struct PaddleZoneTests {
    /// A 1000-point-wide court; 12 % of it is 120 points.
    private let court = CGRect(x: 0, y: 0, width: 1000, height: 500)

    private func range(
        _ side: WinnerSide,
        fold: ClosedRange<CGFloat>? = nil,
        edgeInset: CGFloat = 40,
        allowsAdvance: Bool = true
    ) -> ClosedRange<CGFloat> {
        PaddleZone(court: court, edgeInsets: .uniform(edgeInset), paddleWidth: 20, fold: fold)
            .range(for: side, allowsAdvance: allowsAdvance)
    }

    @Test func withoutFreeMovementOnlyTheBaselineIsAllowed() {
        #expect(range(.playerOne, allowsAdvance: false) == 960...960)
        #expect(range(.playerTwo, allowsAdvance: false) == 40...40)
    }

    @Test func rightPaddleStopsShortOfTheNet() {
        // Center line 500, plus 120 clearance, plus half the paddle width.
        #expect(range(.playerOne) == 630...960)
    }

    @Test func leftPaddleMirrorsTheRightOne() {
        #expect(range(.playerTwo) == 40...370)
    }

    @Test func foldEdgesActAsTheNet() {
        let fold: ClosedRange<CGFloat> = 480...520
        #expect(range(.playerOne, fold: fold) == 650...960)
        #expect(range(.playerTwo, fold: fold) == 40...350)
    }

    @Test func zoneNeverReachesPastTheBaseline() {
        // An inset this large leaves no room to move forward at all.
        #expect(range(.playerOne, edgeInset: 400) == 600...600)
        #expect(range(.playerTwo, edgeInset: 400) == 400...400)
    }

    @Test func baselineSitsAtTheEdgeInset() {
        let zone = PaddleZone(court: court, edgeInsets: .uniform(40), paddleWidth: 20, fold: nil)
        #expect(zone.baseline(for: .playerOne) == 960)
        #expect(zone.baseline(for: .playerTwo) == 40)
    }

    @Test func eachSideUsesItsOwnInset() {
        // A camera on the right only moves the right paddle in.
        let insets = PaddleEdgeInsets(left: 56, right: 113)
        let zone = PaddleZone(court: court, edgeInsets: insets, paddleWidth: 20, fold: nil)
        #expect(zone.baseline(for: .playerOne) == 887)
        #expect(zone.baseline(for: .playerTwo) == 56)
        #expect(zone.range(for: .playerOne, allowsAdvance: true) == 630...887)
        #expect(zone.range(for: .playerTwo, allowsAdvance: true) == 56...370)
    }
}
