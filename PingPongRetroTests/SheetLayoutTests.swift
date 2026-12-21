// SheetLayoutTests.swift
//
// Checks the size of the Mac sheets in different windows.

import CoreGraphics
import Testing
@testable import PingPongRetro

struct SheetLayoutTests {
    @Test func aFullScreenWindowGetsAWideTallSheet() {
        let size = SheetLayout.macSheetSize(in: CGSize(width: 1728, height: 1117))
        #expect(size.width == SheetLayout.macSheetMaximumWidth)
        #expect(size.height == 1117 - 2 * SheetLayout.macSheetVerticalMargin)
    }

    @Test func aMediumWindowKeepsAMarginOnBothSides() {
        let size = SheetLayout.macSheetSize(in: CGSize(width: 1100, height: 800))
        #expect(size.width == 1100 - 2 * SheetLayout.macSheetMargin)
    }

    @Test func theSmallestWindowStillGetsAUsableSheet() {
        let size = SheetLayout.macSheetSize(in: CGSize(width: 900, height: 640))
        #expect(size.width >= SheetLayout.macSheetMinimum.width)
        #expect(size.height >= SheetLayout.macSheetMinimum.height)
    }
}
