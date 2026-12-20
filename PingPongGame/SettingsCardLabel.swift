// SettingsCapsuleLabel.swift
//
// Label of the start screen's Settings button. On Apple TV the focused button
// gets a neon border and glow like the mode cards, instead of the system's
// white platter that would hide its white text.

import SwiftUI

/// Gear and "Settings" on a frosted capsule.
struct SettingsCapsuleLabel: View {
    @Environment(\.isFocused) private var isFocused

    var body: some View {
        Label("Settings", systemImage: "gearshape.fill")
            .font(.subheadline.weight(.semibold))
            .lineLimit(1)
            .fixedSize()
            .foregroundStyle(.white)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(.ultraThinMaterial, in: .capsule)
            .overlay {
                Capsule()
                    .stroke(
                        LinearGradient(colors: [.cyan, .purple], startPoint: .leading, endPoint: .trailing),
                        lineWidth: showsFocus ? 3 : 0
                    )
            }
            .shadow(color: .cyan.opacity(showsFocus ? 0.6 : 0), radius: 16)
            .animation(.easeOut(duration: 0.2), value: showsFocus)
    }

    /// Only Apple TV draws this focus look; elsewhere the system focus ring
    /// and the controller ring show the selection.
    private var showsFocus: Bool {
        #if os(tvOS)
        isFocused
        #else
        false
        #endif
    }
}
