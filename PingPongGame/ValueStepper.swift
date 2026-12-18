// ValueStepper.swift
//
// Step arithmetic for `ValueSlider`'s button mode, kept separate so it can be
// unit tested on every platform.

import Foundation

/// Moves a value by whole steps while keeping it inside a range.
enum ValueStepper {
    /// Returns `value` moved by `step`, rounded to the step grid so repeated
    /// presses don't accumulate floating-point drift, and clamped to `range`.
    static func stepped(_ value: Double, by step: Double, in range: ClosedRange<Double>) -> Double {
        guard step != 0 else { return min(max(value, range.lowerBound), range.upperBound) }
        let size = abs(step)
        let snapped = ((value + step) / size).rounded() * size
        return min(max(snapped, range.lowerBound), range.upperBound)
    }
}
