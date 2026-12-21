// GameState+SceneStatus.swift
//
// Status the scene reports back for the overlays: whether the last point can
// be replayed and which power-up is active.

import Foundation

extension GameState {
    func storeReplayAvailability(_ available: Bool) {
        canReplayLastPoint = available
    }

    func setActivePowerUp(_ powerUp: PowerUpType?) {
        activePowerUp = powerUp
        powerUpStatusText = powerUp?.title
    }
}
