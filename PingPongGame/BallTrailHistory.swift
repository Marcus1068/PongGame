// BallTrailHistory.swift
//
// Remembers where the ball has recently been, so the scene can draw fading
// afterimages behind it that make a fast ball easier to follow.

import CoreGraphics
import Foundation

/// Recent ball positions, timestamped with the scene's play time.
/// The afterimages sit at fixed time offsets behind the ball, so the gaps
/// between them widen as the ball speeds up and show its speed at a glance.
struct BallTrailHistory {
    struct Sample: Equatable {
        let position: CGPoint
        let time: TimeInterval
    }

    /// How far back samples are kept.
    let maxAge: TimeInterval
    private(set) var samples: [Sample] = []

    init(maxAge: TimeInterval) {
        self.maxAge = maxAge
    }

    /// Adds the ball's position for this frame and drops samples that are too old.
    mutating func record(_ position: CGPoint, at time: TimeInterval) {
        samples.append(Sample(position: position, time: time))
        // Keep one sample older than `maxAge`, so `position(ago:)` can still
        // interpolate right up to the limit.
        while samples.count > 2, samples[1].time <= time - maxAge {
            samples.removeFirst()
        }
    }

    /// Forgets the trail, for example when the ball is served again from the
    /// center, so no afterimages streak across the court.
    mutating func clear() {
        samples.removeAll(keepingCapacity: true)
    }

    /// Where the ball was `age` seconds before the newest sample, interpolated
    /// between frames, or `nil` if the history doesn't reach back that far.
    func position(ago age: TimeInterval) -> CGPoint? {
        guard let newest = samples.last, let oldest = samples.first else { return nil }
        let target = newest.time - age
        guard oldest.time <= target else { return nil }

        for index in stride(from: samples.count - 1, to: 0, by: -1) {
            let older = samples[index - 1]
            let newer = samples[index]
            guard older.time <= target else { continue }
            let span = newer.time - older.time
            let fraction = span > 0 ? CGFloat((target - older.time) / span) : 0
            return CGPoint(
                x: older.position.x + (newer.position.x - older.position.x) * fraction,
                y: older.position.y + (newer.position.y - older.position.y) * fraction
            )
        }
        return oldest.position
    }

    /// Number of afterimages for a ball moving at `speedRatio` times the speed
    /// of an unboosted 1.0x serve.
    static func ghostCount(forSpeedRatio speedRatio: CGFloat) -> Int {
        let range = GameConfig.ballTrailGhostCountRange
        let progress = (speedRatio - 1) / (GameConfig.ballTrailFullLengthSpeedRatio - 1)
        let clamped = min(max(progress, 0), 1)
        return range.lowerBound + Int((CGFloat(range.upperBound - range.lowerBound) * clamped).rounded())
    }

    /// How far the trail has turned toward its boost look, from 0 at serve
    /// speed to 1 at the fastest rally. The first boost already shows clearly.
    static func boostProgress(forRallyMultiplier multiplier: CGFloat) -> CGFloat {
        guard multiplier > 1 else { return 0 }
        let rallyProgress = (multiplier - 1) / (GameConfig.maxRallySpeedMultiplier - 1)
        let first = GameConfig.ballTrailFirstBoostProgress
        return min(1, first + (1 - first) * rallyProgress)
    }

    /// How brightly the trail flashes `age` seconds after a speed boost: 1 at
    /// first, then fading ever faster to 0, so it's still bright when the ball
    /// leaves the paddle.
    static func flashStrength(age: TimeInterval) -> CGFloat {
        guard age >= 0, age < GameConfig.ballTrailFlashDuration else { return 0 }
        let progress = CGFloat(age / GameConfig.ballTrailFlashDuration)
        return 1 - progress * progress
    }

    /// How strongly afterimage `number` (1 is right behind the ball) shows,
    /// from just under 1 down toward 0 for the last of `count`.
    static func fade(forGhost number: Int, of count: Int) -> CGFloat {
        guard count > 0 else { return 0 }
        return 1 - CGFloat(number) / CGFloat(count + 1)
    }
}
