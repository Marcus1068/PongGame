// GamepadTargetModifier.swift
//
// Marks a view as one of the items a controller can select on its screen.

import SwiftUI

/// Highlights the view while the screen's controller selection is on it.
struct GamepadTargetModifier: ViewModifier {
    let target: AnyHashable?
    let ring: GamepadRing
    /// How far the ring sits outside the view, so it doesn't cover its content.
    let ringOutset: CGFloat

    @Environment(\.gamepadSelection) private var selection

    func body(content: Content) -> some View {
        let isSelected = target != nil && selection == target
        content
            .environment(\.isGamepadHighlighted, isSelected)
            .overlay {
                if isSelected {
                    GamepadHighlightRing(ring: ring)
                        .padding(-ringOutset)
                }
            }
            .animation(.easeOut(duration: 0.15), value: isSelected)
    }
}

extension View {
    /// Lets a controller select this view as `target`. With a ring the
    /// selection is outlined; without one the view reads
    /// `isGamepadHighlighted` and draws its own highlight.
    func gamepadTarget<Target: Hashable>(
        _ target: Target?,
        ring: GamepadRing = .none,
        ringOutset: CGFloat = 4
    ) -> some View {
        let erasedTarget: AnyHashable? = if let target { AnyHashable(target) } else { nil }
        return modifier(GamepadTargetModifier(target: erasedTarget, ring: ring, ringOutset: ringOutset))
    }
}
