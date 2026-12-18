// TVOptionsView.swift
//
// Settings on Apple TV. The touch and mouse layout of `OptionsView` doesn't
// suit the focus engine, so the TV shows every setting as one full-width row
// in a full-screen list: up and down move between rows and scroll the list,
// select flips or advances a value, left and right step it, and Back closes.

#if os(tvOS)
import SwiftUI

/// Full-screen settings list for the Siri Remote and game controllers.
struct TVOptionsView: View {
    var gameState: GameState
    let onDismiss: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 56) {
                TVScreenTitle("Settings")

                ForEach(sections, id: \.self) { section in
                    VStack(alignment: .leading, spacing: 20) {
                        Text(section.title)
                            .font(.title3.bold())
                            .foregroundStyle(.retroBodyText)

                        ForEach(items(in: section), id: \.self) { item in
                            TVOptionsRow(item: item, gameState: gameState)
                        }
                    }
                }
            }
            .padding(.vertical, 60)
            .frame(maxWidth: 1300, alignment: .leading)
            .frame(maxWidth: .infinity)
        }
        // Keep the glow and growth of the focused row from being cut off.
        .scrollClipDisabled()
        .background(RetroSheetBackground())
        .onExitCommand(perform: onDismiss)
    }

    /// The sections that have rows, in screen order.
    private var sections: [OptionsGamepadItem.Section] {
        var sections: [OptionsGamepadItem.Section] = []
        for item in OptionsGamepadControl.items(for: gameState) where !sections.contains(item.section) {
            sections.append(item.section)
        }
        return sections
    }

    private func items(in section: OptionsGamepadItem.Section) -> [OptionsGamepadItem] {
        OptionsGamepadControl.items(for: gameState).filter { $0.section == section }
    }
}

#Preview {
    TVOptionsView(gameState: GameState()) { }
}
#endif
