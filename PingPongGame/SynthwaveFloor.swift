// SynthwaveFloor.swift
//
// Geometry of the Synthwave grid backdrop: a perspective floor below the
// court's middle whose cross lines glide slowly toward the player.

import CoreGraphics
import Foundation

enum SynthwaveFloor {
    /// Cross lines on the floor at any moment.
    static let crossLineCount = 9
    /// How many line spacings the floor moves per second.
    static let glideSpeed = 0.25
    /// Bends the spacing so lines bunch up near the horizon, like a floor
    /// seen in perspective.
    static let perspective = 2.2
    /// Lines that run from the horizon toward the player, on each side of
    /// the middle.
    static let railsPerSide = 12
    /// Faintest and strongest opacity of a cross line, at the horizon and at
    /// the bottom edge.
    static let opacityRange: ClosedRange<CGFloat> = 0.05 ... 0.17

    /// How far toward the player a cross line has come, from 0 at the
    /// horizon to just under 1 at the bottom edge.
    static func progress(ofLine index: Int, at time: TimeInterval) -> CGFloat {
        let glide = (time * glideSpeed).truncatingRemainder(dividingBy: 1)
        return CGFloat((Double(index) + glide) / Double(crossLineCount))
    }

    /// Vertical position of a cross line, where 0 is the horizon and 1 the
    /// bottom edge.
    static func depth(forProgress progress: CGFloat) -> CGFloat {
        pow(progress, perspective)
    }

    /// Opacity of a cross line: lines brighten as they come closer.
    static func opacity(forProgress progress: CGFloat) -> CGFloat {
        opacityRange.lowerBound + (opacityRange.upperBound - opacityRange.lowerBound) * progress
    }

    /// Where a rail meets the horizon and the bottom edge, as horizontal
    /// offsets from the middle for a court of the given width.
    static func rail(_ index: Int, courtWidth: CGFloat) -> (top: CGFloat, bottom: CGFloat) {
        (CGFloat(index) * courtWidth * 0.0125, CGFloat(index) * courtWidth * 0.146)
    }
}
