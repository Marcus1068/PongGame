// HUDButtonLabel.swift
//
// Icon of a toolbar button. On Apple TV the focused button gets a neon ring
// and glow like the mode cards, instead of the system's white platter that
// would hide the white icon.

import SwiftUI

/// Icon-only label of a toolbar button.
struct HUDButtonLabel: View {
    let title: String
    let systemImage: String

    @Environment(\.isFocused) private var isFocused

    var body: some View {
        Label(title, systemImage: systemImage)
            .labelStyle(.iconOnly)
            .frame(width: Self.size, height: Self.size)
            .contentShape(Rectangle())
            #if os(tvOS)
            .foregroundStyle(.white.opacity(isFocused ? 1 : 0.75))
            .background {
                Circle()
                    .fill(.white.opacity(isFocused ? 0.14 : 0))
                    .overlay {
                        Circle().stroke(
                            LinearGradient(colors: [.cyan, .purple], startPoint: .leading, endPoint: .trailing),
                            lineWidth: isFocused ? 3 : 0
                        )
                    }
                    .shadow(color: .cyan.opacity(isFocused ? 0.6 : 0), radius: 14)
            }
            .animation(.easeOut(duration: 0.2), value: isFocused)
            #endif
    }

    /// Larger on the TV, which is seen from across the room.
    #if os(tvOS)
    private static let size: CGFloat = 64
    #else
    private static let size: CGFloat = 44
    #endif
}
