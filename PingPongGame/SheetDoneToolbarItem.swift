// SheetDoneToolbarItem.swift
//
// The Done button that closes the Settings, Stats and About sheets.

import SwiftUI

/// Toolbar item with the Done button of a sheet.
///
/// On the Mac a primary action belongs in the window's toolbar, which a sheet
/// doesn't have, so the button didn't appear at all. There it's a confirmation
/// action at the sheet's bottom edge, and Escape closes the sheet too. The
/// other platforms keep it in the navigation bar.
struct SheetDoneToolbarItem: ToolbarContent {
    let onDismiss: () -> Void

    var body: some ToolbarContent {
        #if os(macOS)
        ToolbarItem(placement: .confirmationAction) {
            Button("Done", action: onDismiss)
                .keyboardShortcut(.cancelAction)
        }
        #else
        ToolbarItem(placement: .primaryAction) {
            Button("Done", action: onDismiss)
        }
        #endif
    }
}
