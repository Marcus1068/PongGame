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
//  PressScaleButtonLabel.swift
//  PongGame
//
//  The label view of PressScaleButtonStyle. It's a view of its own so it can
//  read the focus state, which a ButtonStyle can't.
//

import SwiftUI

/// Scales a button label down while pressed and, on Apple TV, up while focused.
struct PressScaleButtonLabel<Label: View>: View {
    let label: Label
    let isPressed: Bool

    @Environment(\.isFocused) private var isFocused
    @Environment(\.isGamepadHighlighted) private var isGamepadHighlighted

    var body: some View {
        label
            .scaleEffect(scale)
            .animation(.spring(response: 0.2, dampingFraction: 0.7), value: isPressed)
            .animation(.spring(response: 0.3, dampingFraction: 0.75), value: isFocused)
            .animation(.spring(response: 0.3, dampingFraction: 0.75), value: isGamepadHighlighted)
    }

    private var scale: CGFloat {
        if isPressed { return 0.95 }
        #if os(tvOS)
        if isFocused { return 1.05 }
        #endif
        if isGamepadHighlighted { return 1.05 }
        return 1
    }
}
