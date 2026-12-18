// TouchSurfaceTracker.swift
//
// Turns the Siri Remote's absolute touch position into relative movement, so
// the paddle follows the thumb like a trackpad instead of jumping to wherever
// the thumb lands.

/// Remembers the last touch position and reports how far the thumb moved.
struct TouchSurfaceTracker {
    private var lastY: Float?

    /// Returns the vertical movement since the previous reading. The first
    /// reading of a touch returns zero, and lifting the thumb resets tracking.
    mutating func movement(isTouching: Bool, positionY: Float) -> Float {
        guard isTouching else {
            lastY = nil
            return 0
        }
        defer { lastY = positionY }
        guard let lastY else { return 0 }
        return positionY - lastY
    }
}
