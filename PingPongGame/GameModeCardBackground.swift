// Copyright 2026 Marcus Deuß
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.

//
//  GameModeCardBackground.swift
//  PongGame
//
//  The glass panel behind a mode card. On Apple TV the focused card gets a
//  bright border and a glow in its accent colors, since the remote has no
//  pointer to show which card it will select.
//

import SwiftUI

/// Rounded glass panel with an accent-colored border.
struct GameModeCardBackground: View {
    let accentColors: [Color]
    /// Corner radius of the panel; the Settings button uses a smaller one.
    var cornerRadius: CGFloat = 20

    @Environment(\.isFocused) private var isFocused
    @Environment(\.isGamepadHighlighted) private var isGamepadHighlighted

    /// Whether to draw the focus look: for Apple TV focus, and for the Mac's
    /// controller selection. iPad and Mac keep their own keyboard focus ring.
    private var isHighlighted: Bool {
        #if os(tvOS)
        isFocused || isGamepadHighlighted
        #else
        isGamepadHighlighted
        #endif
    }

    var body: some View {
        RoundedRectangle(cornerRadius: cornerRadius)
            .fill(.ultraThinMaterial)
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(
                        LinearGradient(colors: accentColors.map { $0.opacity(isHighlighted ? 1 : 0.6) },
                                       startPoint: .topLeading, endPoint: .bottomTrailing),
                        lineWidth: isHighlighted ? 4 : 1.5
                    )
            }
            .shadow(color: (accentColors.first ?? .clear).opacity(isHighlighted ? 0.7 : 0), radius: 24)
            .animation(.easeOut(duration: 0.2), value: isHighlighted)
    }
}
