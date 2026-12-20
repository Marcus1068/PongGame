// PaddleEdgeInsetsTests.swift
//
// Checks how far each paddle sits from its side wall on a landscape phone,
// including a closed dual-screen iPhone with its camera in one corner.

import CoreGraphics
import Testing
@testable import PingPongRetro

struct PaddleEdgeInsetsTests {
    @Test func uniformInsetIsTheSameOnBothSides() {
        #expect(PaddleEdgeInsets.uniform(40) == PaddleEdgeInsets(left: 40, right: 40))
    }

    @Test func unobstructedSidesUseTheCompactPhoneInset() {
        let insets = PaddleEdgeInsets.landscapePhone(leftObstruction: 0, rightObstruction: 0, paddleWidth: 26)
        #expect(insets == .uniform(GameConfig.compactPhonePaddleEdgeInset))
    }

    @Test func cameraInOneCornerOnlyMovesThatSideIn() {
        // Closed iPhone Duo in landscape: 84 points covered on the right.
        let insets = PaddleEdgeInsets.landscapePhone(leftObstruction: 0, rightObstruction: 84, paddleWidth: 26)
        #expect(insets.left == GameConfig.compactPhonePaddleEdgeInset)
        #expect(insets.right == 84 + 13 + GameConfig.phoneSafeAreaPaddlePadding)
    }

    @Test func equalSafeAreasKeepThePaddlesSymmetric() {
        // A notched iPhone in landscape reports the same inset on both sides.
        let insets = PaddleEdgeInsets.landscapePhone(leftObstruction: 59, rightObstruction: 59, paddleWidth: 26)
        #expect(insets.left == insets.right)
        #expect(insets.left == 59 + 13 + GameConfig.phoneSafeAreaPaddlePadding)
    }
}
