// SheetLayout.swift
//
// Sizes shared by the Settings, Stats and About screens. On the Mac and Apple
// TV they use the width of the screen with two columns of cards; iPhone and
// iPad keep a single column.

import CoreGraphics

/// Layout measurements of the secondary screens.
enum SheetLayout {
    /// Space between cards in a column.
    static let cardSpacing: CGFloat = 20
    /// Space between the two columns.
    static let columnSpacing: CGFloat = 20

    #if os(tvOS)
    static let usesTwoColumns = true
    /// The TV is viewed from afar with larger type, so the page spans most of
    /// the screen.
    static let contentWidth: CGFloat = 1640
    /// The four summary tiles fit in one row.
    static let summaryColumnCount = 4
    #elseif os(macOS)
    static let usesTwoColumns = true
    static let contentWidth: CGFloat = 1160
    static let summaryColumnCount = 4
    #else
    static let usesTwoColumns = false
    static let contentWidth: CGFloat = 760
    static let summaryColumnCount = 2
    #endif

    /// Distance the Mac sheet keeps from the window's sides.
    static let macSheetMargin: CGFloat = 60
    /// Distance the Mac sheet keeps from the window's top and bottom, so it
    /// stays clear of the toolbar.
    static let macSheetVerticalMargin: CGFloat = 80
    /// The smallest Mac sheet, for the smallest window.
    static let macSheetMinimum = CGSize(width: 780, height: 520)
    /// The widest Mac sheet: the content plus its padding.
    static let macSheetMaximumWidth: CGFloat = contentWidth + 40

    /// The size of a Mac sheet in a window of the given size: as wide as the
    /// content wants within the window, and nearly as tall as the window, so
    /// it fills a full-screen window instead of standing in it as a narrow strip.
    static func macSheetSize(in window: CGSize) -> CGSize {
        CGSize(
            width: max(macSheetMinimum.width, min(macSheetMaximumWidth, window.width - 2 * macSheetMargin)),
            height: max(macSheetMinimum.height, window.height - 2 * macSheetVerticalMargin)
        )
    }
}
