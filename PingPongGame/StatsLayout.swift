// StatsLayout.swift
//
// Sizes for the Stats screen that differ between Apple TV and the other
// platforms. The page width and columns come from `SheetLayout`.

import CoreGraphics

/// Layout measurements of the Stats screen. The TV is viewed from afar with
/// larger type, so its icons are larger.
enum StatsLayout {
    #if os(tvOS)
    static let achievementIconWidth: CGFloat = 48
    #else
    static let achievementIconWidth: CGFloat = 24
    #endif
}
