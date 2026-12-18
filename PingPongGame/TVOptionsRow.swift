// TVOptionsRow.swift
//
// One setting on the Apple TV settings list. Select flips a switch or moves a
// choice to its next value; left and right step the value either way. Both
// use the same rules as the controller on the Mac's settings screen.

#if os(tvOS)
import SwiftUI

/// A focusable row that shows and changes one setting.
struct TVOptionsRow: View {
    let item: OptionsGamepadItem
    var gameState: GameState

    var body: some View {
        Button {
            OptionsGamepadControl.activate(item, in: gameState)
        } label: {
            TVOptionsRowLabel(item: item, gameState: gameState)
        }
        .buttonStyle(TVOptionsRowButtonStyle())
        .onMoveCommand { direction in
            switch direction {
            case .left: OptionsGamepadControl.adjust(item, by: -1, in: gameState)
            case .right: OptionsGamepadControl.adjust(item, by: 1, in: gameState)
            default: break
            }
        }
    }
}
#endif
