// StatsLayout.swift
//
// Sizes for the Stats screen that differ between Apple TV and the other
// platforms.

import CoreGraphics

/// Layout measurements of the Stats screen. The TV is viewed from afar with
/// larger type, so the page uses more of its width there, as the TV settings
/// list does, and the four summary tiles fit in one row.
enum StatsLayout {
    #if os(tvOS)
    static let contentWidth: CGFloat = 1300
    static let achievementIconWidth: CGFloat = 48
    static let summaryColumnCount = 4
    #else
    static let contentWidth: CGFloat = 760
    static let achievementIconWidth: CGFloat = 24
    static let summaryColumnCount = 2
    #endif
}
