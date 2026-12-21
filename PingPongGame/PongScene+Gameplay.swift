// PongScene+Gameplay.swift
//
// Implements the frame-by-frame gameplay rules for PongScene.
// This file advances the ball, moves the AI paddle, resolves paddle bounces,
// awards points, and triggers rally-based effects such as speed boosts.

import SpriteKit

extension PongScene {
    /// Advances the ball for one frame and reflects it off the top/bottom walls.
    func updateBallPosition(deltaTime: CGFloat) {
        let speedMultiplier = ballSpeedMultiplier
        ballPositionBeforeMove = ball.position
        applyBallSpin(ballTime: deltaTime * speedMultiplier)
        ball.position.x += ballVelocity.dx * deltaTime * speedMultiplier
        ball.position.y += ballVelocity.dy * deltaTime * speedMultiplier

        if ball.position.y <= playfield.minY + ballRadius || ball.position.y >= playfield.maxY - ballRadius {
            ballVelocity.dy *= -1
            // The wall takes the spin off the ball, so it doesn't curve back into it.
            ballSpin = 0
            ball.position.y = max(playfield.minY + ballRadius, min(playfield.maxY - ballRadius, ball.position.y))
            playWallSound()
            flashBall()
            triggerBounceHaptics()
            rumbleControllers(.wallBounce)
        }
    }

    /// Moves the left paddle: the second player's keys on the Mac, the
    /// computer in a one-player match, and nothing for the Endless wall.
    func updateOpponentPaddle(deltaTime: CGFloat) {
        switch gameState?.gameMode {
        case .twoPlayers:
            #if os(macOS)
            updateOpponentPaddleForKeyboard(deltaTime: deltaTime)
            #endif
        case .onePlayer:
            updateComputerAI(deltaTime: deltaTime)
        case .endless, nil:
            break
        }
    }

    /// How much faster than `ballVelocity` the ball currently moves: rally
    /// speed boosts, slowed by an active Slow Ball power-up.
    var ballSpeedMultiplier: CGFloat {
        let slowMotionMultiplier: CGFloat = activePowerUpOwner != nil && gameState?.activePowerUp == .slowMotion
            ? GameConfig.slowMotionMultiplier
            : 1
        return currentSpeedMultiplier * slowMotionMultiplier
    }

    /// Moves the computer paddle toward a style-dependent target, then blends
    /// that target with the center line to simulate imperfect reactions.
    func updateComputerAI(deltaTime: CGFloat) {
        guard let gameState else { return }

        let speed = gameState.difficulty.trackingSpeed * courtSpeedScale * deltaTime
        let targetY: CGFloat

        switch gameState.aiStyle {
        case .balanced:
            // Simply track the live ball position for a straightforward rally.
            targetY = ball.position.y
        case .defensive:
            // Stay closer to center so the AI overcommits less on steep angles.
            targetY = playfield.midY + (ball.position.y - playfield.midY) * 0.6
        case .aggressive:
            // Look slightly ahead in the ball's path, especially when the ball
            // is already traveling toward the AI paddle.
            let predictionWindow: CGFloat = ballVelocity.dx < 0 ? 0.22 : 0.08
            targetY = ball.position.y + ballVelocity.dy * predictionWindow
        case .mirror:
            // Copy the human paddle across the center line, then switch to the
            // ball as it approaches so the computer can still return shots.
            targetY = MirrorAI.targetY(
                ball: ball.position,
                ballVelocity: ballVelocity,
                playerPaddleY: playerPaddle.position.y,
                court: playfield
            )
        }

        // Reaction bias lets lower difficulties drift partway back toward center
        // instead of perfectly chasing the computed target.
        let reactionBias = gameState.difficulty.reactionBias
        let adjustedTarget = targetY * reactionBias + playfield.midY * (1 - reactionBias)
        if opponentPaddle.position.y < adjustedTarget - 4 {
            opponentPaddle.position.y += speed
        } else if opponentPaddle.position.y > adjustedTarget + 4 {
            opponentPaddle.position.y -= speed
        }

        updateComputerAdvance(deltaTime: deltaTime)
        clampPaddlesToBounds()
    }

    /// Checks whether the ball touched the paddle it is moving toward at any
    /// point during this frame, with a short cooldown to avoid double-counting
    /// one impact.
    func checkCollisions(currentTime: TimeInterval) {
        guard currentTime - lastCollisionTime > GameConfig.paddleCollisionCooldown else { return }

        if ballVelocity.dx > 0,
           let contact = contactPoint(with: .playerOne) {
            // Rewind to where the ball met the paddle, so a fast ball that has
            // already moved past it in this frame bounces off the right spot.
            ball.position = contact
            handlePaddleCollision(
                with: .playerOne,
                paddle: playerPaddle,
                paddleHeight: playerPaddleHeight,
                paddleColor: currentVisualTheme.scenePlayerColor
            )
            lastCollisionTime = currentTime
        } else if ballVelocity.dx < 0,
                  let contact = contactPoint(with: .playerTwo) {
            ball.position = contact
            handlePaddleCollision(
                with: .playerTwo,
                paddle: opponentPaddle,
                paddleHeight: opponentPaddleHeight,
                paddleColor: currentVisualTheme.sceneOpponentColor
            )
            lastCollisionTime = currentTime
        }
    }

    /// Where the ball touched `side`'s paddle during this frame, if it did,
    /// taking into account how far the paddle itself moved.
    func contactPoint(with side: WinnerSide) -> CGPoint? {
        let isPlayer = side == .playerOne
        let paddle: SKShapeNode = isPlayer ? playerPaddle : opponentPaddle
        return PaddleCollision.contactPoint(
            ball: (ballPositionBeforeMove, ball.position),
            paddle: (isPlayer ? playerPaddleLastPosition : opponentPaddleLastPosition, paddle.position),
            paddleSize: CGSize(width: basePaddleWidth, height: isPlayer ? playerPaddleHeight : opponentPaddleHeight),
            ballRadius: ballRadius,
            faceDirection: isPlayer ? -1 : 1
        )
    }

    /// Reflects the ball off a paddle, choosing a new vertical component from the
    /// hit offset and applying any pending curve-shot or rally-speed effects.
    func handlePaddleCollision(
        with side: WinnerSide,
        paddle: SKShapeNode,
        paddleHeight: CGFloat,
        paddleColor: SKColor
    ) {
        let paddleHalfHeight = paddleHeight / 2
        // Map the contact point to -1...1 so hits near the paddle tips launch at
        // steeper angles than hits near the center.
        let isEndlessWall = gameState?.gameMode == .endless && side == .playerTwo
        // The Endless wall spans the whole court, so its contact point would
        // make every return predictable; it sends the ball back at a random angle.
        let hitPosition = isEndlessWall
            ? CGFloat.random(in: -GameConfig.endlessWallMaxAngle ... GameConfig.endlessWallMaxAngle)
            : max(-1, min(1, (ball.position.y - paddle.position.y) / paddleHalfHeight))
        let horizontalDirection: CGFloat = side == .playerOne ? -1 : 1
        // Every return leaves the paddle at exactly the configured base speed; only
        // the angle changes. Rally speed-ups come from `currentSpeedMultiplier`,
        // which is capped, so the speed cannot compound on off-center hits.
        let baseMagnitude = scaledBaseBallSpeed
        let verticalComponent = hitPosition * baseMagnitude * 0.82
            + releaseCurveShot(for: side, baseMagnitude: baseMagnitude)

        // Rescale (dx, dy) back to the base speed, keeping the chosen angle.
        let scale = baseMagnitude / hypot(baseMagnitude, verticalComponent)
        ballVelocity.dx = baseMagnitude * scale * horizontalDirection
        ballVelocity.dy = verticalComponent * scale
        applyReturnSpin(by: side)
        // Snap the ball just outside the paddle face so the next frame does not
        // start with the ball still intersecting the same paddle.
        let faceOffset = basePaddleWidth / 2 + ballRadius
        ball.position.x = paddle.position.x + (side == .playerOne ? -faceOffset : faceOffset)

        // In Endless only the player's returns count; the wall just plays the ball back.
        let countsAsHit = !isEndlessWall
        if countsAsHit {
            rallyHitCount += 1
            lastHitter = side
            gameState?.registerHit()
            gameState?.registerRallyLength(rallyHitCount)
            gameState?.registerEndlessReturn()
        }

        let isSpeedBoost = countsAsHit && isRallySpeedingUp
            && rallyHitCount % speedBoostInterval == 0
        if isSpeedBoost {
            currentSpeedMultiplier = min(maxSpeedMultiplier, currentSpeedMultiplier * GameConfig.speedBoostStep)
            gameState?.registerSpeedBoost()
            let multiplier = Double(currentSpeedMultiplier).formatted(.number.precision(.fractionLength(1)))
            gameState?.showHighlight(String(localized: "Speed boost x\(multiplier)"))
            showSpeedBoostEffect()
        }

        if spawnedPowerUp == nil,
           gameState?.gameMode != .endless,
           !(gameState?.enabledPowerUps.isEmpty ?? true),
           rallyHitCount % GameConfig.powerUpSpawnEveryHits == 0 {
            spawnPowerUp()
        }

        playBlipSound(for: side)
        createPaddleHitEffect(at: ball.position, color: paddleColor)
        pulsePaddle(paddle)
        triggerPaddleHaptics()
        // A boost is felt by every player; a plain return only by the hitter.
        if isSpeedBoost {
            rumbleControllers(.speedBoost)
        } else {
            rumbleControllers(.paddleHit, for: side)
        }
    }

    /// The extra vertical kick of a pending Curve Shot power-up on its
    /// owner's return, or 0. Releasing it uses it up.
    func releaseCurveShot(for side: WinnerSide, baseMagnitude: CGFloat) -> CGFloat {
        guard pendingCurveOwner == side else { return 0 }
        pendingCurveOwner = nil
        gameState?.showHighlight(String(localized: "Curve shot released"))
        return (side == .playerOne ? -1 : 1) * baseMagnitude * GameConfig.curveShotStrength
    }

    /// Whether returns speed the ball up: always in Endless, otherwise when
    /// speed boosts are switched on.
    var isRallySpeedingUp: Bool {
        gameState?.gameMode == .endless || gameState?.isSpeedBoostEnabled == true
    }

    /// How many counted hits lead to the next speed boost.
    var speedBoostInterval: Int {
        gameState?.gameMode == .endless ? GameConfig.endlessBoostEveryReturns : GameConfig.speedBoostEveryHits
    }

    /// The fastest the rally may get. Endless keeps speeding up a little longer.
    var maxSpeedMultiplier: CGFloat {
        gameState?.gameMode == .endless ? GameConfig.endlessMaxSpeedMultiplier : GameConfig.maxRallySpeedMultiplier
    }

    /// Displays a short banner in the middle of the court when a rally speed
    /// boost activates, clear of the score header and the controls.
    func showSpeedBoostEffect() {
        showCourtBanner(String(localized: "SPEED BOOST"))
    }

    /// Flashes `text` in a rounded box in the middle of the court for about
    /// eight tenths of a second by default, in the theme's banner colors.
    /// - Parameter hold: How long the banner stays fully visible.
    func showCourtBanner(_ text: String, hold: TimeInterval = 0.5) {
        let label = SKLabelNode(text: text)
        label.fontName = "AvenirNext-Bold"
        label.fontSize = 30
        label.fontColor = currentVisualTheme.speedBoostTextColor
        // Center the glyphs on the node so the text sits inside the banner box.
        label.verticalAlignmentMode = .center
        label.position = CGPoint(x: bannerCenterX, y: frame.midY)
        label.zPosition = 999

        // Wide enough for the longest translation, but never narrower than
        // the original banner.
        let width = max(250, label.frame.width + 48)
        let background = SKShapeNode(rectOf: CGSize(width: width, height: 52), cornerRadius: 18)
        background.fillColor = currentVisualTheme.speedBoostBackgroundColor
        background.strokeColor = .clear
        background.alpha = 0
        background.position = label.position
        background.zPosition = 998

        addChild(background)
        addChild(label)

        background.run(.sequence([
            .fadeAlpha(to: 0.9, duration: 0.1),
            .wait(forDuration: hold),
            .fadeOut(withDuration: 0.2),
            .removeFromParent()
        ]))
        label.run(.sequence([
            .fadeIn(withDuration: 0.1),
            .wait(forDuration: hold),
            .fadeOut(withDuration: 0.2),
            .removeFromParent()
        ]))
    }

    /// Detects when the ball has fully crossed either goal line.
    func checkScore() {
        if ball.position.x < frame.minX - ballRadius {
            finalizePoint(for: .playerOne)
        } else if ball.position.x > frame.maxX + ballRadius {
            finalizePoint(for: .playerTwo)
        }
    }

    /// Commits a scored point by saving the just-finished replay frames, updating
    /// `GameState`, and either resetting the serve or freezing on match end.
    func finalizePoint(for scorer: WinnerSide) {
        // Capture the rally before GameState advances, so the replay always shows
        // the exact sequence that produced the point.
        lastPointReplay = replayBuffer
        gameState?.storeReplayAvailability(!lastPointReplay.isEmpty)
        replayBuffer.removeAll(keepingCapacity: true)
        gameState?.registerPoint(for: scorer)
        rumbleControllers(.pointLost, for: scorer.opponent)

        if case .winner = gameState?.gamePhase {
            ballVelocity = .zero
        } else {
            resetBall()
        }
    }
}
