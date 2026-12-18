// PauseEndMatchLabel.swift
//
// Label of the pause screen's End Match button: a quiet translucent capsule
// that ranks below Resume. On Apple TV the focused button sits on a light
// platter, so its text turns dark there to stay readable.

import SwiftUI

/// Secondary capsule label for ending a paused match.
struct PauseEndMatchLabel: View {
    @Environment(\.isFocused) private var isFocused

    var body: some View {
        Text(.endMatch)
            .font(.headline)
            .foregroundStyle(usesDarkText ? .black : .white)
            .padding(.horizontal, 32)
            .padding(.vertical, 12)
            .background(.white.opacity(0.16), in: Capsule())
    }

    /// Dark text only on Apple TV's light focus platter.
    private var usesDarkText: Bool {
        #if os(tvOS)
        isFocused
        #else
        false
        #endif
    }
}
