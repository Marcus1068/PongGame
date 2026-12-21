// QuitCardButton.swift
//
// The Mac start screen's Quit button. In full screen the menu bar is hidden,
// so the game offers its own way out, as Mac games usually do in their main menu.

#if os(macOS)
import AppKit
import SwiftUI

/// Small card button that quits the game from the start screen.
struct QuitCardButton: View {
    var body: some View {
        Button(action: Self.quit) {
            SmallCardLabel(title: .startScreenQuit, systemImage: "power", accentColors: [.pink, .orange])
        }
        .buttonStyle(PressScaleButtonStyle())
        .gamepadTarget(StartScreenTarget.quit)
    }

    /// Quits the app the same way as Quit in the app menu.
    static func quit() {
        NSApp.terminate(nil)
    }
}
#endif
