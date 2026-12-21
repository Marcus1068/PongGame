// GameWindowFullScreen.swift
//
// macOS-only helper that switches the main game window in and out of
// full-screen mode from the Settings sheet.
//

#if os(macOS)
import AppKit

/// Enters or leaves full-screen mode for the main game window.
///
/// AppKit ignores `toggleFullScreen(_:)` while a sheet is attached to the
/// window, and Settings is such a sheet. So when a sheet is open, the sheet is
/// closed first and the window switches once it is gone.
enum GameWindowFullScreen {
    /// The main game window, never a sheet attached to it.
    static var gameWindow: NSWindow? {
        NSApp.windows.first { $0.sheetParent == nil && $0.styleMask.contains(.titled) && $0.isVisible }
            ?? NSApp.mainWindow
    }

    /// Whether the game window is in full-screen mode.
    static var isFullScreen: Bool {
        gameWindow?.styleMask.contains(.fullScreen) ?? false
    }

    /// Switches the game window to the given mode.
    /// - Parameters:
    ///   - isOn: `true` for full screen, `false` for a normal window.
    ///   - closeSheet: Closes the sheet the request came from, if one is open.
    static func set(_ isOn: Bool, closeSheet: () -> Void) {
        guard let window = gameWindow,
              window.styleMask.contains(.fullScreen) != isOn else { return }
        guard window.attachedSheet != nil else {
            window.toggleFullScreen(nil)
            return
        }

        // Start listening before the sheet begins to close.
        let sheetEnded = NotificationCenter.default.notifications(
            named: NSWindow.didEndSheetNotification,
            object: window
        )
        Task { @MainActor in
            for await _ in sheetEnded.map({ _ in () }) {
                break
            }
            // Let AppKit finish detaching the sheet before switching.
            try? await Task.sleep(for: .milliseconds(100))
            if window.styleMask.contains(.fullScreen) != isOn {
                window.toggleFullScreen(nil)
            }
        }
        closeSheet()
    }
}
#endif
