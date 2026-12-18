// PongScene+TVInput.swift
//
// Apple TV input beyond paddle movement with game controllers. A connected
// keyboard works like on the Mac: W/S or the arrow keys for the right paddle,
// I/K for the left one, and Space to pause. A gamepad's Menu button pauses.
// Up and down move commands (remote swipes the system reports only as focus
// moves, such as the Simulator's remote) nudge the right paddle.

#if os(tvOS)
import GameController
import SpriteKit

extension PongScene {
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
    func applyPendingMoveCommands(deltaTime: CGFloat) {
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
}
#endif
