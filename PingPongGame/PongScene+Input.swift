// PongScene+Input.swift
//
// Handles platform-specific player input for PongScene.
// iOS uses direct touch tracking, including separate touches for each paddle in
// two-player mode. The Mac maps keyboard keys to paddle movement and pause, and
// a mouse or trackpad drag moves a paddle like a finger. With free movement on,
// paddles also follow sideways, within their zone.

import SpriteKit
#if os(iOS)
import UIKit
#endif

extension PongScene {
    #if os(iOS)
    /// Claims new touches for the appropriate paddle and immediately moves that
    /// paddle to the touch location.
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard gameState?.gamePhase == .playing || gameState?.gamePhase == .paused else { return }
        for touch in touches {
            let location = touch.location(in: self)
            if gameState?.gameMode == .twoPlayers {
                // Each side keeps its own touch identity so two players can drag
                // both paddles at the same time without stealing control.
                if location.x >= frame.midX, playerTouch == nil {
                    playerTouch = touch
                    movePaddle(.playerOne, to: location)
                } else if location.x < frame.midX, opponentTouch == nil {
                    opponentTouch = touch
                    movePaddle(.playerTwo, to: location)
                }
            } else if playerTouch == nil {
                playerTouch = touch
                movePaddle(.playerOne, to: location)
            }
        }
    }

    /// Continues dragging whichever paddle previously claimed each touch.
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard gameState?.gamePhase == .playing else { return }
        for touch in touches {
            let location = touch.location(in: self)
            if touch === playerTouch {
                movePaddle(.playerOne, to: location)
            } else if touch === opponentTouch {
                movePaddle(.playerTwo, to: location)
            }
        }
    }

    /// Releases any paddle assignment for touches that ended.
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        for touch in touches {
            if touch === playerTouch { playerTouch = nil }
            if touch === opponentTouch { opponentTouch = nil }
        }
    }

    /// Treats cancelled touches the same as ended touches to avoid leaving a
    /// paddle permanently bound to a stale touch reference.
    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        touchesEnded(touches, with: event)
    }

    #endif

    #if os(macOS)
    /// Records pressed keys for continuous movement and lets Space/Escape toggle pause.
    override func keyDown(with event: NSEvent) {
        if event.keyCode == 49 || event.keyCode == 53 {
            gameState?.togglePause()
            return
        }
        if let characters = event.charactersIgnoringModifiers {
            keysPressed.insert(characters)
        }
    }

    /// Removes released keys from the active key set.
    override func keyUp(with event: NSEvent) {
        if let characters = event.charactersIgnoringModifiers {
            keysPressed.remove(characters)
        }
    }

    /// Applies continuous keyboard movement for player one on macOS: W/S or
    /// the up and down arrows, and A/D or the left and right arrows.
    func updatePlayerPaddleForKeyboard(deltaTime: CGFloat) {
        guard gameState?.gamePhase == .playing else { return }
        let direction = PaddleInputMath.keyDirection(
            upPressed: isAnyKeyPressed("w", "W", Self.arrowKey(NSUpArrowFunctionKey)),
            downPressed: isAnyKeyPressed("s", "S", Self.arrowKey(NSDownArrowFunctionKey)),
            leftPressed: isAnyKeyPressed("a", "A", Self.arrowKey(NSLeftArrowFunctionKey)),
            rightPressed: isAnyKeyPressed("d", "D", Self.arrowKey(NSRightArrowFunctionKey))
        )
        movePaddle(.playerOne, by: direction * (Self.keyboardPaddleSpeed * deltaTime))
    }

    /// Applies continuous keyboard movement for player two in macOS
    /// two-player mode: I/K for up and down, J/L for left and right.
    func updateOpponentPaddleForKeyboard(deltaTime: CGFloat) {
        guard gameState?.gameMode == .twoPlayers, gameState?.gamePhase == .playing else { return }
        let direction = PaddleInputMath.keyDirection(
            upPressed: isAnyKeyPressed("i", "I"),
            downPressed: isAnyKeyPressed("k", "K"),
            leftPressed: isAnyKeyPressed("j", "J"),
            rightPressed: isAnyKeyPressed("l", "L")
        )
        movePaddle(.playerTwo, by: direction * (Self.keyboardPaddleSpeed * deltaTime))
    }

    /// Paddle speed with the keyboard, in points per second.
    private static let keyboardPaddleSpeed: CGFloat = 520

    /// The character AppKit reports for an arrow key.
    private static func arrowKey(_ functionKey: Int) -> String {
        String(Character(UnicodeScalar(UInt16(functionKey)) ?? " "))
    }

    private func isAnyKeyPressed(_ keys: String...) -> Bool {
        keys.contains { keysPressed.contains($0) }
    }

    /// Starts a drag of the paddle on the clicked side. In a one-player match
    /// the click moves the player's paddle wherever it lands.
    override func mouseDown(with event: NSEvent) {
        guard gameState?.gamePhase == .playing else { return }
        let location = event.location(in: self)
        let side: WinnerSide = gameState?.gameMode == .twoPlayers && location.x < frame.midX ? .playerTwo : .playerOne
        mouseDraggedSide = side
        movePaddle(side, to: location)
    }

    /// Moves the dragged paddle with the pointer.
    override func mouseDragged(with event: NSEvent) {
        guard gameState?.gamePhase == .playing, let side = mouseDraggedSide else { return }
        movePaddle(side, to: event.location(in: self))
    }

    /// Ends the drag.
    override func mouseUp(with event: NSEvent) {
        mouseDraggedSide = nil
    }
    #endif
}
