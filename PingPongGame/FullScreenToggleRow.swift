// FullScreenToggleRow.swift
//
// macOS-only settings row that toggles the main game window between windowed
// and full-screen mode, staying in sync when the user uses the green button.
//

#if os(macOS)
import AppKit
import SwiftUI

/// A toggle that enters or leaves full-screen mode for the main game window.
///
/// macOS can't switch a window to full screen while Settings is attached to it
/// as a sheet, so changing the toggle closes Settings and then switches.
struct FullScreenToggleRow: View {
    /// Closes the Settings sheet.
    let onCloseSettings: () -> Void

    @State private var isFullScreen = false

    var body: some View {
        Toggle(isOn: $isFullScreen) {
            VStack(alignment: .leading, spacing: 4) {
                Text(.fullScreenTitle)
                Text(.fullScreenDetail)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .onAppear { isFullScreen = GameWindowFullScreen.isFullScreen }
        .onChange(of: isFullScreen) { _, newValue in
            GameWindowFullScreen.set(newValue, closeSheet: onCloseSettings)
        }
        .task {
            // Keep the toggle in sync with the green button / keyboard shortcut.
            for await _ in NotificationCenter.default.notifications(named: NSWindow.didEnterFullScreenNotification)
                .map({ _ in () }) {
                isFullScreen = true
            }
        }
        .task {
            for await _ in NotificationCenter.default.notifications(named: NSWindow.didExitFullScreenNotification)
                .map({ _ in () }) {
                isFullScreen = false
            }
        }
    }
}
#endif
