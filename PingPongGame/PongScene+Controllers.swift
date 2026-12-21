// PongScene+Controllers.swift
//
// Game controller input on every platform. Gamepads use the left thumbstick
// or the D-pad, and on Apple TV the Siri Remote's touch surface works like a
// trackpad. Up and down always move the paddle; left and right do when free
// movement is on. In a two-player match the first controller moves the right
// paddle and the second moves the left one; in a one-player match every
// controller moves the player. Outside Apple TV a gamepad's Menu button
// (Options on a DualSense) pauses through `GamepadMenuInput`, which also runs
// the menus.

import GameController
import SpriteKit

extension PongScene {
    /// Applies this frame's controller input to the paddles.
    func updatePaddlesForControllers(deltaTime: CGFloat) {
        guard let gameState, gameState.gamePhase == .playing else {
            remoteTouchTrackers.removeAll()
            #if os(tvOS)
            pendingMoveCommandOffset = .zero
            #endif
            return
        }

        let isTwoPlayers = gameState.gameMode == .twoPlayers
        for (index, controller) in Self.orderedControllers().enumerated() {
            if isTwoPlayers && index > 1 { break }
            let movement = paddleMovement(for: controller, deltaTime: deltaTime)
            movePaddle(isTwoPlayers && index == 1 ? .playerTwo : .playerOne, by: movement)
        }
        #if os(tvOS)
        applyKeyboardMovement(isTwoPlayers: isTwoPlayers, deltaTime: deltaTime)
        applyPendingMoveCommands(deltaTime: deltaTime)
        #endif
        clampPaddlesToBounds()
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
    private func paddleMovement(for controller: GCController, deltaTime: CGFloat) -> CGVector {
        let courtHeight = playfield.height

        if let gamepad = controller.extendedGamepad {
            var axis = CGVector(
                dx: PaddleInputMath.stickAxis(gamepad.leftThumbstick.xAxis.value),
                dy: PaddleInputMath.stickAxis(gamepad.leftThumbstick.yAxis.value)
            )
            if gamepad.dpad.up.isPressed {
                axis.dy = 1
            } else if gamepad.dpad.down.isPressed {
                axis.dy = -1
            }
            if gamepad.dpad.right.isPressed {
                axis.dx = 1
            } else if gamepad.dpad.left.isPressed {
                axis.dx = -1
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
            let delta = tracker.movement(
                isTouching: isTouching,
                position: SIMD2(remote.dpad.xAxis.value, remote.dpad.yAxis.value)
            )
            remoteTouchTrackers[key] = tracker
            return PaddleInputMath.touchMovement(delta: delta, courtHeight: courtHeight)
        }

        return .zero
    }
}
