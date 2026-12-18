// PongScene+Controllers.swift
//
// Game controller input on Apple TV. The Siri Remote's touch surface works like
// a trackpad, and gamepads use the left thumbstick or the D-pad. In a
// two-player match the first controller moves the right paddle and the second
// moves the left one; in a one-player match every controller moves the player.
// A connected keyboard works like on the Mac: W/S or the arrow keys for the
// right paddle, I/K for the left one, and Space to pause. Up and down move
// commands (remote swipes the system reports only as focus moves, such as
// the Simulator's remote) nudge the right paddle.

#if os(tvOS)
import GameController
import SpriteKit

extension PongScene {
    /// Applies this frame's controller input to the paddles.
    func updatePaddlesForControllers(deltaTime: CGFloat) {
        guard let gameState, gameState.gamePhase == .playing else {
            remoteTouchTrackers.removeAll()
            pendingMoveCommandOffset = 0
            return
        }

        let isTwoPlayers = gameState.gameMode == .twoPlayers
        for (index, controller) in Self.orderedControllers().enumerated() {
            if isTwoPlayers && index > 1 { break }
            let movement = paddleMovement(for: controller, deltaTime: deltaTime)
            if isTwoPlayers && index == 1 {
                opponentPaddle.position.y += movement
            } else {
                playerPaddle.position.y += movement
            }
        }
        applyKeyboardMovement(isTwoPlayers: isTwoPlayers, deltaTime: deltaTime)
        applyPendingMoveCommands(deltaTime: deltaTime)
        clampPaddlesToBounds()
    }

    /// Queues a paddle nudge for an up or down move command. Ignored when a
    /// Siri Remote or the keyboard already moves the paddle directly, so the
    /// same swipe or key press doesn't count twice.
    func handleMoveCommand(upward: Bool) {
        guard gameState?.gamePhase == .playing else { return }
        let remoteIsReadDirectly = GCController.controllers().contains { controller in
            controller.microGamepad != nil && controller.extendedGamepad == nil
        }
        let keyboard = Self.keyboardInput()
        let arrowIsHeld = [GCKeyCode.upArrow, .downArrow].contains { key in
            keyboard?.button(forKeyCode: key)?.isPressed ?? false
        }
        guard !remoteIsReadDirectly, !arrowIsHeld else { return }
        let step = PaddleInputMath.moveCommandCourtHeights * frame.height
        pendingMoveCommandOffset += upward ? step : -step
    }

    /// Plays out queued move-command nudges a little each frame.
    private func applyPendingMoveCommands(deltaTime: CGFloat) {
        guard pendingMoveCommandOffset != 0 else { return }
        let maxStep = PaddleInputMath.moveCommandCourtHeightsPerSecond * frame.height * deltaTime
        let (movement, remaining) = PaddleInputMath.drainPendingMovement(pendingMoveCommandOffset, maxStep: maxStep)
        playerPaddle.position.y += movement
        pendingMoveCommandOffset = remaining
    }

    /// Toggles pause when Space is pressed. Called every frame, including
    /// while paused, and reacts only to the moment the key goes down.
    func handleKeyboardPauseKey() {
        let isPressed = Self.keyboardInput()?.button(forKeyCode: .spacebar)?.isPressed ?? false
        defer { keyboardPauseKeyWasPressed = isPressed }
        guard isPressed, !keyboardPauseKeyWasPressed,
              let gameState, gameState.gamePhase == .playing || gameState.gamePhase == .paused
        else { return }
        gameState.togglePause()
    }

    /// Moves the paddles with the keyboard, using the Mac's key layout.
    private func applyKeyboardMovement(isTwoPlayers: Bool, deltaTime: CGFloat) {
        guard let keyboard = Self.keyboardInput() else { return }
        func isPressed(_ key: GCKeyCode) -> Bool {
            keyboard.button(forKeyCode: key)?.isPressed ?? false
        }
        let courtHeight = frame.height

        let playerAxis = PaddleInputMath.keyAxis(
            upPressed: isPressed(.keyW) || isPressed(.upArrow),
            downPressed: isPressed(.keyS) || isPressed(.downArrow)
        )
        playerPaddle.position.y += PaddleInputMath.stickMovement(
            axis: playerAxis, courtHeight: courtHeight, deltaTime: deltaTime
        )

        if isTwoPlayers {
            let opponentAxis = PaddleInputMath.keyAxis(upPressed: isPressed(.keyI), downPressed: isPressed(.keyK))
            opponentPaddle.position.y += PaddleInputMath.stickMovement(
                axis: opponentAxis, courtHeight: courtHeight, deltaTime: deltaTime
            )
        }
    }

    /// The keys of a connected keyboard, if there is one.
    private static func keyboardInput() -> GCKeyboardInput? {
        GCKeyboard.coalesced?.keyboardInput
    }

    /// Connected controllers with gamepads first, so a gamepad is player one
    /// when both a gamepad and the remote are present.
    static func orderedControllers() -> [GCController] {
        let controllers = GCController.controllers()
        let gamepads = controllers.filter { $0.extendedGamepad != nil }
        let others = controllers.filter { $0.extendedGamepad == nil }
        return gamepads + others
    }

    /// How far one controller moves its paddle this frame.
    private func paddleMovement(for controller: GCController, deltaTime: CGFloat) -> CGFloat {
        let courtHeight = frame.height

        if let gamepad = controller.extendedGamepad {
            var axis = PaddleInputMath.stickAxis(gamepad.leftThumbstick.yAxis.value)
            if gamepad.dpad.up.isPressed {
                axis = 1
            } else if gamepad.dpad.down.isPressed {
                axis = -1
            }
            return PaddleInputMath.stickMovement(axis: axis, courtHeight: courtHeight, deltaTime: deltaTime)
        }

        if let remote = controller.microGamepad {
            // Absolute positions let the tracker measure real thumb movement.
            remote.reportsAbsoluteDpadValues = true
            remote.allowsRotation = false
            let surface = controller.physicalInputProfile.buttons[GCInputDirectionalTouchSurfaceButton]
            let isTouching = surface?.isTouched
                ?? (remote.dpad.xAxis.value != 0 || remote.dpad.yAxis.value != 0)

            let key = ObjectIdentifier(controller)
            var tracker = remoteTouchTrackers[key] ?? TouchSurfaceTracker()
            let delta = tracker.movement(isTouching: isTouching, positionY: remote.dpad.yAxis.value)
            remoteTouchTrackers[key] = tracker
            return PaddleInputMath.touchMovement(delta: delta, courtHeight: courtHeight)
        }

        return 0
    }
}
#endif
