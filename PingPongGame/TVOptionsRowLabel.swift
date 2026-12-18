// TVOptionsRowLabel.swift
//
// The look of an Apple TV settings row: name and explanation on the left, the
// current value on the right. The focused row gets a bright neon border and
// glow, and arrows around values that left and right can step.

#if os(tvOS)
import SwiftUI

/// Name, explanation and value of one setting.
struct TVOptionsRowLabel: View {
    let item: OptionsGamepadItem
    var gameState: GameState

    @Environment(\.isFocused) private var isFocused

    var body: some View {
        HStack(spacing: 32) {
            VStack(alignment: .leading, spacing: 6) {
                Text(item.title)
                    .font(.headline)
                    .foregroundStyle(.white)
                if let subtitle = item.subtitle(in: gameState) {
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.6))
                        .lineLimit(2)
                }
            }

            Spacer(minLength: 24)

            if let isOn = OptionsGamepadControl.isSwitchOn(item, in: gameState) {
                Text(item.value(in: gameState))
                    .font(.headline)
                    .foregroundStyle(isOn ? .cyan : .white.opacity(0.5))
            } else {
                HStack(spacing: 16) {
                    Image(systemName: "chevron.left")
                    Text(item.value(in: gameState))
                        .font(.headline)
                        .monospacedDigit()
                    Image(systemName: "chevron.right")
                }
                .foregroundStyle(.white)
                .font(.callout.bold())
            }
        }
        .padding(.horizontal, 36)
        .padding(.vertical, 22)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: 20)
                .fill(.white.opacity(isFocused ? 0.14 : 0.06))
                .overlay {
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(
                            LinearGradient(colors: [.cyan, .purple], startPoint: .leading, endPoint: .trailing),
                            lineWidth: isFocused ? 4 : 0
                        )
                }
                .shadow(color: .cyan.opacity(isFocused ? 0.55 : 0), radius: 22)
        }
        .scaleEffect(isFocused ? 1.02 : 1)
        .animation(.spring(response: 0.3, dampingFraction: 0.75), value: isFocused)
    }
}
#endif
