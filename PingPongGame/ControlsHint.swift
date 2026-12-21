// ControlsHint.swift
//
// The short reminder of the controls shown below the court during a match.
// On the Mac, iPhone and iPad it switches to the controller buttons as soon
// as a game controller is connected.

import SwiftUI

/// Names the controls for this platform and match. With free movement on, the
/// keyboard and remote hints mention the sideways keys and swipes too.
struct ControlsHint: View {
    let isTwoPlayers: Bool
    let isFreeMovementEnabled: Bool
    /// Connected game controllers; Apple TV names them in every hint anyway.
    var controllerCount = 0

    var body: some View {
        #if os(tvOS)
        // Fainter than elsewhere: it stays on screen for the whole match.
        Group {
            if isTwoPlayers {
                Text(.tvControlsHintTwoPlayers)
            } else if isFreeMovementEnabled {
                Text(.tvControlsHintFree)
            } else {
                Text(.tvControlsHint)
            }
        }
        .font(.caption)
        .foregroundStyle(.white.opacity(0.3))
        #else
        Group {
            switch ControlsHintKind.kind(isTwoPlayers: isTwoPlayers, controllerCount: controllerCount) {
            case .builtIn:
                BuiltInControlsHint(isTwoPlayers: isTwoPlayers, isFreeMovementEnabled: isFreeMovementEnabled)
            case .controller:
                Text(.controlsHintController)
            case .controllerAndBuiltIn:
                #if os(macOS)
                Text(isFreeMovementEnabled ? .controlsHintMacControllerAndKeysFree : .controlsHintMacControllerAndKeys)
                #else
                Text(.controlsHintControllerAndTouch)
                #endif
            case .twoControllers:
                Text(.controlsHintTwoControllers)
            }
        }
        .font(.caption)
        .foregroundStyle(.white.opacity(0.5))
        #endif
    }
}
