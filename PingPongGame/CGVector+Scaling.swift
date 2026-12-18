// CGVector+Scaling.swift
//
// Scales a direction into a movement, used for paddle input.

import CoreGraphics

extension CGVector {
    /// The vector with both components multiplied by `factor`.
    static func * (vector: CGVector, factor: CGFloat) -> CGVector {
        CGVector(dx: vector.dx * factor, dy: vector.dy * factor)
    }
}
