// GamepadMenuInput.swift
//
// Reads connected game controllers for menu navigation. The app runs `run()`
// on the Mac, where the system offers no controller navigation of app screens;
// Apple TV moves its focus with controllers by itself. Views watch
// `latestEvent` and react to the commands that apply to them.

import GameController
import Observation

/// Publishes menu commands from every connected gamepad.
@MainActor
@Observable
final class GamepadMenuInput {
    /// The most recent command, or `nil` before the first one.
    private(set) var latestEvent: GamepadMenuEvent?
    /// How many gamepads are connected.
    private(set) var connectedCount = 0

    /// Whether a gamepad is connected. Screens only show their selection
    /// highlight then, so mouse and keyboard players never see it.
    var isConnected: Bool { connectedCount > 0 }

    /// Deflection of the left stick that counts as a direction.
    private static let stickThreshold: Float = 0.5

    /// Samples the controllers about 60 times a second until cancelled.
    func run() async {
        var reader = GamepadMenuReader()
        var serial = 0
        while !Task.isCancelled {
            let gamepads = GCController.controllers().compactMap(\.extendedGamepad)
            if connectedCount != gamepads.count {
                connectedCount = gamepads.count
            }

            let held = gamepads.reduce(into: Set<GamepadMenuCommand>()) { held, gamepad in
                held.formUnion(Self.heldCommands(on: gamepad))
            }
            let time = ProcessInfo.processInfo.systemUptime
            // One command per frame: two at once would reach the views as a
            // single change, and frames are short enough not to lose presses.
            if let command = reader.commands(held: held, at: time).first {
                serial += 1
                latestEvent = GamepadMenuEvent(command: command, serial: serial)
            }

            try? await Task.sleep(for: .milliseconds(16))
        }
    }

    /// The menu inputs currently held on one gamepad.
    private static func heldCommands(on gamepad: GCExtendedGamepad) -> Set<GamepadMenuCommand> {
        let stickX = gamepad.leftThumbstick.xAxis.value
        let stickY = gamepad.leftThumbstick.yAxis.value
        var held = Set<GamepadMenuCommand>()
        if gamepad.dpad.up.isPressed || stickY > stickThreshold { held.insert(.moveUp) }
        if gamepad.dpad.down.isPressed || stickY < -stickThreshold { held.insert(.moveDown) }
        if gamepad.dpad.left.isPressed || stickX < -stickThreshold { held.insert(.moveLeft) }
        if gamepad.dpad.right.isPressed || stickX > stickThreshold { held.insert(.moveRight) }
        if gamepad.buttonA.isPressed { held.insert(.activate) }
        if gamepad.buttonB.isPressed { held.insert(.back) }
        if gamepad.buttonMenu.isPressed { held.insert(.menu) }
        return held
    }
}
