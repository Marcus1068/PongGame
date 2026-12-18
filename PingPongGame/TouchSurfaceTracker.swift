// TouchSurfaceTracker.swift
//
// Turns the Siri Remote's absolute touch position into relative movement, so
// the paddle follows the thumb like a trackpad instead of jumping to wherever
// the thumb lands.

/// Remembers the last touch position and reports how far the thumb moved.
struct TouchSurfaceTracker {
    private var lastPosition: SIMD2<Float>?

    /// Returns the movement on both axes since the previous reading. The first
    /// reading of a touch returns zero, and lifting the thumb resets tracking.
    mutating func movement(isTouching: Bool, position: SIMD2<Float>) -> SIMD2<Float> {
        guard isTouching else {
            lastPosition = nil
            return .zero
        }
        defer { lastPosition = position }
        guard let lastPosition else { return .zero }
        return position - lastPosition
    }
}
