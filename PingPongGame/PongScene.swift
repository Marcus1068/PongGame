// PongScene.swift
//
// Defines the SpriteKit scene that runs a live Pong match.
// PongScene owns the gameplay nodes, per-frame mutable state, replay data,
// active power-up timers, and audio hooks while syncing with GameState.

import SpriteKit
import AVFoundation
#if os(iOS)
import UIKit
#endif

/// Snapshot of one rendered gameplay frame.
/// The replay system stores these lightweight samples and replays them verbatim
/// to show the previous point without re-running live game logic.
struct SceneReplayFrame {
    let ballPosition: CGPoint
    let playerPaddlePosition: CGPoint
    let opponentPaddlePosition: CGPoint
}

/// Main SpriteKit scene for PingPong Retro.
/// SpriteKit calls `update(_:)` every frame, and this scene delegates that work
/// to focused setup, gameplay, input, replay, and effects extensions.
@MainActor
final class PongScene: SKScene {
    // MARK: - External State

    weak var gameState: GameState?

    // MARK: - Scene Nodes

    var ball: SKShapeNode!
    var playerPaddle: SKShapeNode!
    var opponentPaddle: SKShapeNode!
    var centerLineContainer = SKNode()
    /// Fading afterimages behind the ball; see PongScene+BallTrail.swift.
    var ballTrailGhosts: [SKShapeNode] = []
    /// Boost progress the afterimages were last colored for.
    var appliedTrailBoostProgress: CGFloat = 0
    /// The flash strength the afterimages are currently colored for.
    var appliedTrailFlash: CGFloat = 0
    /// `playTime` of the last speed boost while its flash may still show.
    var ballTrailFlashStart: TimeInterval?
    var ballTrailHistory = BallTrailHistory(
        maxAge: GameConfig.ballTrailGhostInterval * Double(GameConfig.ballTrailGhostCountRange.upperBound)
    )
    var sceneBackground: SKShapeNode!
    /// The backdrop behind the court; see PongScene+CourtBackground.swift.
    var courtBackgroundNodes = CourtBackgroundNodes()
    var powerUpNode: SKShapeNode?
    var powerUpLabel: SKLabelNode?

    // MARK: - Ball & Match State

    var ballVelocity = CGVector(dx: 0, dy: 0)
    /// Spin from the last return, -1...1, which curves the ball up or down;
    /// see BallSpin.swift.
    var ballSpin: CGFloat = 0
    /// Where the ball was before this frame's move, so collisions can check the
    /// whole path instead of only the end point.
    var ballPositionBeforeMove = CGPoint.zero
    var currentSpeedMultiplier: CGFloat = 1
    var lastBallSpeedSetting: Double = 1
    var rallyHitCount = 0
    var lastHitter: WinnerSide?
    var lastCollisionTime: TimeInterval = 0
    var lastUpdateTime: TimeInterval?
    var lastVisualTheme: VisualTheme?
    var lastSoundEnabled: Bool?
    var lastSoundVolume: Double?
    var lastObservedGamePhase: GamePhase?
    /// Accumulated time spent in `.playing`. Unlike SpriteKit's `currentTime`, it
    /// does not advance during pause or replay, so timers based on it freeze too.
    var playTime: TimeInterval = 0
    /// Seconds the ball still waits at center court before the serve flies.
    var serveHoldRemaining: TimeInterval = 0
    /// Whether the deciding ball of a match is sailing over the line in slow
    /// motion; see PongScene+MatchFinale.swift.
    var isMatchFinale = false
    /// Zooms in during the finale; the scene uses no camera otherwise.
    let finaleCamera = SKCameraNode()
    /// Mirrors the system's Reduce Motion setting, which `PongGameView` passes
    /// in. When on, the scene drops effects that scale or scatter.
    var reducesMotion = false

    // MARK: - Replay State

    var replayBuffer: [SceneReplayFrame] = []
    var lastPointReplay: [SceneReplayFrame] = []
    var replayIndex = 0
    var isReplayingLastPoint = false
    var replayReturnPhase: GamePhase = .playing
    var liveFrameBeforeReplay: SceneReplayFrame?

    // MARK: - Power-Up State

    var spawnedPowerUp: PowerUpType?
    var activePowerUpUntil: TimeInterval?
    var activePowerUpOwner: WinnerSide?
    var pendingCurveOwner: WinnerSide?
    var playerPaddleHeight: CGFloat
    var opponentPaddleHeight: CGFloat

    // MARK: - Geometry

    let basePaddleWidth: CGFloat
    let basePaddleHeight: CGFloat
    #if os(tvOS)
    let ballRadius = GameConfig.televisionBallRadius
    #else
    let ballRadius = GameConfig.defaultBallRadius
    #endif

    // MARK: - Reserved Regions

    var lastReservedRegionCheck: TimeInterval = 0
    var appliedPaddleInsets = PaddleEdgeInsets.uniform(0)
    var appliedFoldRange: ClosedRange<CGFloat>?
    /// Court speed factor the current ball velocity was computed with.
    var appliedSpeedScale: CGFloat = 1
    /// Where each paddle was at the end of the previous frame, so collisions
    /// can account for a paddle that moved toward the ball.
    var playerPaddleLastPosition = CGPoint.zero
    var opponentPaddleLastPosition = CGPoint.zero
    /// How fast each paddle moves up and down, which sets the spin of a hit.
    var playerPaddleMotion = PaddleMotion()
    var opponentPaddleMotion = PaddleMotion()

    // MARK: - Audio

    var blipEngine: AVAudioEngine?
    let blipPlayerNode = AVAudioPlayerNode()
    var playerBlipBuffer: AVAudioPCMBuffer?
    var opponentBlipBuffer: AVAudioPCMBuffer?
    var wallBounceBuffer: AVAudioPCMBuffer?

    // MARK: - Input State

    var keysPressed = Set<String>()

    #if os(iOS)
    var playerTouch: UITouch?
    var opponentTouch: UITouch?
    #endif

    /// Vibrates game controllers that support haptics.
    let controllerRumble = ControllerRumble()

    /// Per-remote touch tracking for trackpad-style paddle movement.
    var remoteTouchTrackers: [ObjectIdentifier: TouchSurfaceTracker] = [:]
    #if os(macOS)
    /// The paddle a mouse or trackpad drag moves, if one is in progress.
    var mouseDraggedSide: WinnerSide?
    #endif
    #if os(tvOS)
    /// Whether Space was down last frame, so holding it toggles pause only once.
    var keyboardPauseKeyWasPressed = false
    /// Whether a gamepad's Menu button was down last frame.
    var controllerMenuButtonWasPressed = false
    /// Paddle travel still to play out from remote swipes and arrow presses.
    var pendingMoveCommandOffset = CGVector.zero
    #endif

    init(gameState: GameState) {
        self.gameState = gameState
        #if os(iOS)
        self.basePaddleWidth = UIDevice.current.userInterfaceIdiom == .phone ? 26 : 20
        self.basePaddleHeight = UIDevice.current.userInterfaceIdiom == .pad ? 130 : 100
        #elseif os(tvOS)
        self.basePaddleWidth = GameConfig.televisionPaddleSize.width
        self.basePaddleHeight = GameConfig.televisionPaddleSize.height
        #else
        self.basePaddleWidth = 20
        self.basePaddleHeight = 100
        #endif
        self.playerPaddleHeight = self.basePaddleHeight
        self.opponentPaddleHeight = self.basePaddleHeight
        super.init(size: .zero)
    }

    required init?(coder aDecoder: NSCoder) {
        nil
    }

    override func willMove(from view: SKView) {
        blipPlayerNode.stop()
        blipEngine?.stop()
    }

    /// Builds the scene graph and applies the current settings the first time the
    /// SpriteKit view presents this scene.
    override func didMove(to view: SKView) {
        backgroundColor = .clear
        setupScene()
        setupCourtBackground()
        setupCenterLine()
        setupBall()
        setupBallTrail()
        setupPaddles()
        setupAudio()
        resetBall()
        applyVisualTheme(theme: gameState?.visualTheme ?? .synthwave)
        lastBallSpeedSetting = gameState?.ballSpeed ?? 1.0

        #if os(macOS)
        view.window?.makeFirstResponder(view)
        #endif
    }

    /// Rebuilds geometry that depends on the scene frame whenever the hosting
    /// window or device size changes.
    override func didChangeSize(_ oldSize: CGSize) {
        guard sceneBackground != nil else { return }
        updateBackgroundPath()
        physicsBody = SKPhysicsBody(edgeLoopFrom: frame)

        centerLineContainer.removeAllChildren()
        setupCenterLine()
        rebuildCourtBackground()

        // Keep a rally going at the same crossing time when the court is resized,
        // for example when a dual-screen iPhone opens or closes.
        let newSpeedScale = courtSpeedScale
        if appliedSpeedScale > 0 {
            let ratio = newSpeedScale / appliedSpeedScale
            ballVelocity.dx *= ratio
            ballVelocity.dy *= ratio
        }
        appliedSpeedScale = newSpeedScale

        appliedPaddleInsets = paddleEdgeInsets
        appliedFoldRange = activeFoldRange
        playerPaddle.position.x = frame.maxX - appliedPaddleInsets.right
        opponentPaddle.position.x = frame.minX + appliedPaddleInsets.left
        if isEndlessCourt {
            // The wall follows the new court height.
            applyOpponentPaddleShape()
        }
        updateCenterLineVisibility()
        clampPaddlesToBounds()
        recordPaddlePositions()
        clampBallToBounds()
        // The court just changed size, so old positions no longer line up.
        clearBallTrail()
        endMatchFinale()
        layoutPowerUpIfNeeded()
    }

    /// Checks pause buttons that are read every frame rather than delivered
    /// as events: Space on an Apple TV keyboard and a gamepad's Menu button,
    /// which tvOS passes only to the game. On the Mac the Menu button pauses
    /// through `GamepadMenuInput`, together with its pause menu.
    private func handlePolledPauseInput() {
        #if os(tvOS)
        handleKeyboardPauseKey()
        handleControllerMenuButton()
        #endif
    }

    /// Main frame loop. It keeps settings in sync, advances gameplay while the
    /// match is live, and records frames for the replay system.
    override func update(_ currentTime: TimeInterval) {
        guard let gameState else { return }

        let deltaTime: TimeInterval
        if let lastUpdateTime {
            // Clamp unusually large frame gaps so a pause or hitch does not make
            // the ball jump across the court in a single update.
            deltaTime = min(max(currentTime - lastUpdateTime, 0), 1.0 / 20.0)
        } else {
            // Seed timing and replay state on the first callback; there is no
            // previous frame to simulate against yet.
            lastUpdateTime = currentTime
            captureReplayFrame()
            return
        }
        lastUpdateTime = currentTime

        refreshReservedRegionLayoutIfNeeded(currentTime: currentTime)
        applyLiveSettingsIfNeeded()
        applyVisualThemeIfNeeded()
        applyCourtBackgroundIfNeeded()
        handlePhaseTransitionIfNeeded()
        updateCourtBackground(deltaTime: deltaTime)

        if isReplayingLastPoint {
            updateReplayFrame()
            return
        }

        handlePolledPauseInput()

        guard case .playing = gameState.gamePhase else {
            return
        }

        gameState.registerPlayTime(deltaTime)
        gameState.advanceHighlightTimer(by: deltaTime)
        gameState.updateRemainingMatchTime(elapsed: deltaTime)
        guard case .playing = gameState.gamePhase else { return }

        playTime += deltaTime
        updateActivePowerUpState(currentTime: playTime)
        if advanceServeHold(by: deltaTime) {
            // The ball waits at center court; a collision check must not sweep
            // from where the last rally ended.
            ballPositionBeforeMove = ball.position
        } else {
            updateMatchFinale()
            updateBallPosition(deltaTime: CGFloat(deltaTime) * ballTimeScale)
        }

        updateOpponentPaddle(deltaTime: CGFloat(deltaTime))

        #if os(macOS)
        updatePlayerPaddleForKeyboard(deltaTime: CGFloat(deltaTime))
        #endif
        updatePaddlesForControllers(deltaTime: CGFloat(deltaTime))

        checkPowerUpCollection(currentTime: playTime)
        trackPaddleMotion(deltaTime: CGFloat(deltaTime))
        checkCollisions(currentTime: currentTime)
        recordPaddlePositions()
        checkScore()
        updateBallTrail()
        captureReplayFrame()
    }

    /// Starts playback of the recorded frames from the most recent point while
    /// preserving enough live state to resume the current match afterward.
    func startLastPointReplay() {
        guard !isReplayingLastPoint, !lastPointReplay.isEmpty, let gameState else { return }
        replayReturnPhase = gameState.gamePhase
        liveFrameBeforeReplay = SceneReplayFrame(
            ballPosition: ball.position,
            playerPaddlePosition: playerPaddle.position,
            opponentPaddlePosition: opponentPaddle.position
        )
        isReplayingLastPoint = true
        endMatchFinale()
        replayIndex = 0
        gameState.beginReplay()
        gameState.showHighlight(String(localized: "Replaying last point"), duration: nil)
        clearBallTrail()
        stopServeBlink()
    }
}
