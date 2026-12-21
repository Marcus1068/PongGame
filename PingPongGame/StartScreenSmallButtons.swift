// StartScreenSmallButtons.swift
//
// The small buttons next to the start screen's tagline: Settings everywhere,
// and Quit on the Mac, where the menu bar hides in full screen and not every
// player knows Command-Q.

import SwiftUI

/// Settings, and on the Mac Quit, side by side.
struct StartScreenSmallButtons: View {
    let onShowOptions: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            SettingsCardButton(action: onShowOptions)
            #if os(macOS)
            QuitCardButton()
            #endif
        }
    }
}
