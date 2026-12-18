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
//  PressScaleButtonStyle.swift
//  PongGame
//
//  Created by Marcus Deuß on 25.02.26.
//  Shared button style that makes presses feel more tactile by briefly shrinking
//  the label with a spring animation. It is reused by prominent controls such
//  as the mode cards so interactions feel consistent across the app.
//

import SwiftUI

/// Reusable `ButtonStyle` that adds a subtle press-down animation to buttons.
/// On Apple TV the focused button also grows slightly, so it's clear which one
/// the remote will select.
struct PressScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        PressScaleButtonLabel(label: configuration.label, isPressed: configuration.isPressed)
    }
}
