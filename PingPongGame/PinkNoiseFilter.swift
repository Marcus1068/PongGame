// PinkNoiseFilter.swift
//
// Turns white noise into pink noise for the crowd under the winner jingles.

import Foundation

/// Paul Kellet-style filter that turns white noise into a warmer pink-noise
/// crowd bed. Each stage is a leaky integrator with its own feedback and gain.
struct PinkNoiseFilter {
    private static let feedback: [Float] = [0.99886, 0.99332, 0.96900, 0.86650, 0.55, -0.7616]
    private static let gains: [Float] = [0.0555179, 0.0750759, 0.1538520, 0.3104856, 0.5329522, -0.016898]
    private var stages = [Float](repeating: 0, count: 6)

    /// Filters one white-noise sample and returns the pink-noise sample.
    mutating func next(white: Float) -> Float {
        var sum: Float = 0
        for index in stages.indices {
            stages[index] = Self.feedback[index] * stages[index] + white * Self.gains[index]
            sum += stages[index]
        }
        return (sum + white * 0.115926 + white * 0.5362) * 0.11
    }
}
