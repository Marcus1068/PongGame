// ComputerAdvance.swift
//
// How far toward the net the computer opponent (the left paddle) moves when
// free movement is on. While the ball travels away it moves up to a forward
// position set by difficulty and play style. When the ball comes back, the
// difficulty decides how well it judges whether to stay there: Easy holds its
// ground and can be caught out, Medium backs off from steep balls, and Hard
// works out where the ball will arrive and keeps only as far forward as it can
// still reach it from.

import CoreGraphics

/// Picks the computer paddle's position across its zone.
struct ComputerAdvance {
    /// Positions Hard tries, from the furthest forward back to the baseline.
    static let reachSteps = 10
    /// Share of half the paddle's height that may still meet the ball, so
    /// the paddle doesn't need to center on it to count as reaching it.
    static let reachTolerance: CGFloat = 0.8

    /// The x positions the computer paddle may use; the baseline is the
    /// lower bound, the forward limit the upper one.
    let zone: ClosedRange<CGFloat>
    let difficulty: Difficulty
    let style: AIStyle

    /// The furthest forward this difficulty and style go, as a share of the zone.
    var maxShare: CGFloat {
        difficulty.maxAdvanceShare * style.advanceFactor
    }

    /// The x position the computer paddle should move toward.
    func targetX(in situation: ComputerAdvanceSituation) -> CGFloat {
        position(forShare: targetShare(in: situation))
    }

    /// The position to move toward, as a share of the zone.
    func targetShare(in situation: ComputerAdvanceSituation) -> CGFloat {
        let velocity = situation.ballVelocity
        guard velocity.dx < 0 else {
            // The ball travels away: take up the forward position. Mirror copies
            // how far forward the player stands instead.
            if style == .mirror {
                return min(situation.playerAdvanceShare, difficulty.maxAdvanceShare)
            }
            return maxShare
        }

        let current = share(ofPosition: situation.paddle.x)
        switch difficulty.approachReading {
        case .holds:
            return current
        case .retreatsWhenSteep:
            let steepness = min(abs(velocity.dy) / abs(velocity.dx), 1)
            return min(current, maxShare * (1 - steepness * style.retreatFactor))
        case .checksReach:
            return furthestReachableShare(in: situation)
        }
    }

    /// The furthest forward position, up to `maxShare`, from which the paddle
    /// can still get to where the ball arrives; the baseline when none can.
    func furthestReachableShare(in situation: ComputerAdvanceSituation) -> CGFloat {
        for step in stride(from: Self.reachSteps, through: 0, by: -1) {
            let share = maxShare * CGFloat(step) / CGFloat(Self.reachSteps)
            if canReach(fromShare: share, in: situation) {
                return share
            }
        }
        return 0
    }

    /// Whether the paddle, standing at `share` of its zone, can move up or
    /// down far enough to meet the ball before it arrives.
    func canReach(fromShare share: CGFloat, in situation: ComputerAdvanceSituation) -> Bool {
        let faceLine = position(forShare: share) + situation.paddleSize.width / 2 + situation.ballRadius
        guard let time = BallPrediction.time(toReach: faceLine, from: situation.ball, velocity: situation.ballVelocity),
              let arrival = BallPrediction.height(
                atLine: faceLine,
                from: situation.ball,
                velocity: situation.ballVelocity,
                court: situation.court,
                ballRadius: situation.ballRadius
              )
        else { return false }
        let reach = situation.paddleSize.height / 2 * Self.reachTolerance
        let distance = max(abs(arrival - situation.paddle.y) - reach, 0)
        return distance <= situation.verticalSpeed * time
    }

    /// The x position at `share` of the zone.
    func position(forShare share: CGFloat) -> CGFloat {
        zone.lowerBound + (zone.upperBound - zone.lowerBound) * share
    }

    /// How far the x position `position` lies into the zone, from 0 at the
    /// baseline to 1 at the limit.
    func share(ofPosition position: CGFloat) -> CGFloat {
        let width = zone.upperBound - zone.lowerBound
        guard width > 0 else { return 0 }
        return min(max((position - zone.lowerBound) / width, 0), 1)
    }
}
