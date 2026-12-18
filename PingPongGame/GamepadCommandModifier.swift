// GamepadCommandModifier.swift
//
// Delivers controller menu commands to a screen, unless a sheet in front of
// it has taken over.

import SwiftUI

/// Calls `action` for each controller command while the screen may respond.
struct GamepadCommandModifier: ViewModifier {
    let action: (GamepadMenuCommand) -> Void

    @Environment(GamepadMenuInput.self) private var gamepad: GamepadMenuInput?
    @Environment(\.gamepadEventsEnabled) private var isEnabled

    func body(content: Content) -> some View {
        content.onChange(of: gamepad?.latestEvent) { _, event in
            guard isEnabled, let event else { return }
            action(event.command)
        }
    }
}

extension View {
    /// Performs `action` for each menu command from a game controller.
    func onGamepadCommand(perform action: @escaping (GamepadMenuCommand) -> Void) -> some View {
        modifier(GamepadCommandModifier(action: action))
    }
}
