// PongScene+TVInput.swift
//
// Apple TV input beyond paddle movement with game controllers. A connected
// keyboard works like on the Mac: W/A/S/D or the arrow keys for the right
// paddle, I/J/K/L for the left one, and Space to pause. A gamepad's Menu
// button pauses. Move commands (remote swipes the system reports only as focus
// moves, such as the Simulator's remote) nudge the right paddle; left and
// right only do so with free movement on.

#if os(tvOS)
import GameController
import SpriteKit

extension PongScene {
    /// Queues a paddle nudge for a move command, given as a direction such as
    /// (0, 1) for up. Ignored when a Siri Remote or the keyboard already moves
    /// the paddle directly, so the same swipe or key press doesn't count twice.
    func handleMoveCommand(_ direction: CGVector) {
        guard gameState?.gamePhase == .playing else { return }
        let remoteIsReadDirectly = GCController.controllers().contains { controller in
            controller.microGamepad != nil && controller.extendedGamepad == nil
        }
        let keyboard = Self.keyboardInput()
        let arrowIsHeld = [GCKeyCode.upArrow, .downArrow, .leftArrow, .rightArrow].contains { key in
            keyboard?.button(forKeyCode: key)?.isPressed ?? false
        }
        guard !remoteIsReadDirectly, !arrowIsHeld else { return }
        let step = PaddleInputMath.moveCommandCourtHeights * playfield.height
        pendingMoveCommandOffset.dx += direction.dx * step
        pendingMoveCommandOffset.dy += direction.dy * step
    }

    /// Plays out queued move-command nudges a little each frame.
    func applyPendingMoveCommands(deltaTime: CGFloat) {
        guard pendingMoveCommandOffset != .zero else { return }
        let maxStep = PaddleInputMath.moveCommandCourtHeightsPerSecond * playfield.height * deltaTime
        let horizontal = PaddleInputMath.drainPendingMovement(pendingMoveCommandOffset.dx, maxStep: maxStep)
        let vertical = PaddleInputMath.drainPendingMovement(pendingMoveCommandOffset.dy, maxStep: maxStep)
        movePaddle(.playerOne, by: CGVector(dx: horizontal.movement, dy: vertical.movement))
        // Sideways nudges are dropped while free movement is off, instead of
        // waiting to be played out once it is turned on.
        let canAdvance = gameState?.isFreeMovementEnabled ?? false
        pendingMoveCommandOffset = CGVector(dx: canAdvance ? horizontal.remaining : 0, dy: vertical.remaining)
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

    /// Toggles pause when the Menu button of any gamepad is pressed (≡ on an
    /// Xbox controller, Options on a DualSense). Like Space, it reacts only to
    /// the moment the button goes down.
    func handleControllerMenuButton() {
        let isPressed = GCController.controllers().contains { controller in
            controller.extendedGamepad?.buttonMenu.isPressed ?? false
        }
        defer { controllerMenuButtonWasPressed = isPressed }
        guard isPressed, !controllerMenuButtonWasPressed,
              let gameState, gameState.gamePhase == .playing || gameState.gamePhase == .paused
        else { return }
        gameState.togglePause()
    }

    /// Moves the paddles with the keyboard, using the Mac's key layout.
    func applyKeyboardMovement(isTwoPlayers: Bool, deltaTime: CGFloat) {
        guard let keyboard = Self.keyboardInput() else { return }
        func isPressed(_ keys: GCKeyCode...) -> Bool {
            keys.contains { keyboard.button(forKeyCode: $0)?.isPressed ?? false }
        }
        let courtHeight = playfield.height

        let playerDirection = PaddleInputMath.keyDirection(
            upPressed: isPressed(.keyW, .upArrow),
            downPressed: isPressed(.keyS, .downArrow),
            leftPressed: isPressed(.keyA, .leftArrow),
            rightPressed: isPressed(.keyD, .rightArrow)
        )
        movePaddle(.playerOne, by: PaddleInputMath.stickMovement(
            axis: playerDirection, courtHeight: courtHeight, deltaTime: deltaTime
        ))

        if isTwoPlayers {
            let opponentDirection = PaddleInputMath.keyDirection(
                upPressed: isPressed(.keyI),
                downPressed: isPressed(.keyK),
                leftPressed: isPressed(.keyJ),
                rightPressed: isPressed(.keyL)
            )
            movePaddle(.playerTwo, by: PaddleInputMath.stickMovement(
                axis: opponentDirection, courtHeight: courtHeight, deltaTime: deltaTime
            ))
        }
    }

    /// The keys of a connected keyboard, if there is one.
    private static func keyboardInput() -> GCKeyboardInput? {
        GCKeyboard.coalesced?.keyboardInput
    }
}
#endif
