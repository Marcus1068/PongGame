// PongScene+ControllerRumble.swift
//
// Game controller vibration on every platform, following the Haptics setting.

import GameController
import SpriteKit

extension PongScene {
    /// Vibrates the controllers of `side`, or every playing controller when
    /// `side` is `nil`.
    func rumbleControllers(_ event: ControllerRumbleEvent, for side: WinnerSide? = nil) {
        guard let gameState, gameState.isHapticsEnabled else { return }
        let controllers = Self.orderedControllers()
        guard !controllers.isEmpty else { return }
        let indices = ControllerRumbleTargets.indices(
            for: side,
            isTwoPlayers: gameState.gameMode == .twoPlayers,
            controllerCount: controllers.count
        )
        controllerRumble.play(event, on: indices.map { controllers[$0] })
    }
}
