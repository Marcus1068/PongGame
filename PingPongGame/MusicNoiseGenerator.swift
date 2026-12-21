// MusicNoiseGenerator.swift
//
// Repeatable noise for the background loop's drums.

import Foundation

/// Repeatable white noise, so every render of the loop sounds the same.
nonisolated struct MusicNoiseGenerator {
    private var state: UInt32 = 0x1234_5678
    private var previous: Float = 0

    /// White noise between -1 and 1.
    mutating func next() -> Float {
        // xorshift32
        state ^= state << 13
        state ^= state >> 17
        state ^= state << 5
        return Float(state) / Float(UInt32.max) * 2 - 1
    }

    /// Noise with the low end removed, for the hi-hat's hiss.
    mutating func nextBright() -> Float {
        let white = next()
        defer { previous = white }
        return (white - previous) / 2
    }
}
