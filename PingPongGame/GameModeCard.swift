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
//  GameModeCard.swift
//  PongGame
//
//  Created by Marcus Deuß on 25.02.26.
//  Reusable selection card shown in the mode picker. It wraps an icon, title,
//  and subtitle in a large button treatment so choosing between one-player and
//  two-player modes feels like selecting an arcade cabinet menu item.
//

import SwiftUI

/// Large, reusable mode-selection button used by the overlay that asks players
/// which kind of match they want to start.
struct GameModeCard: View {
    /// How the card arranges its icon and text.
    enum Style {
        /// Icon above the text, for side-by-side cards.
        case tall
        /// Icon beside the text, for cards stacked in a narrow column.
        case compact
    }

    let icon: String
    let title: LocalizedStringKey
    let subtitle: LocalizedStringKey
    let accentColors: [Color]
    var style: Style = .tall
    let action: () -> Void

    @ScaledMetric private var iconSize: CGFloat = 48
    @ScaledMetric private var compactIconSize: CGFloat = 34

    var body: some View {
        Button(action: action) {
            Group {
                switch style {
                case .tall:
                    VStack(spacing: 16) {
                        iconView(size: iconSize)
                        labels(alignment: .center, subtitleLines: 1)
                    }
                    .padding(.vertical, 32)
                case .compact:
                    HStack(spacing: 16) {
                        // A shared icon width keeps both cards' text aligned.
                        iconView(size: compactIconSize)
                            .frame(width: compactIconSize * 1.7)
                        labels(alignment: .leading, subtitleLines: 2)
                        Spacer(minLength: 0)
                    }
                    .padding(.vertical, 18)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 16)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(.ultraThinMaterial)
                    .overlay {
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(
                                LinearGradient(colors: accentColors.map { $0.opacity(0.6) },
                                               startPoint: .topLeading, endPoint: .bottomTrailing),
                                lineWidth: 1.5
                            )
                    }
            )
        }
        .buttonStyle(PressScaleButtonStyle())
    }

    private func iconView(size: CGFloat) -> some View {
        Image(systemName: icon)
            .font(.system(size: size, weight: .semibold))
            .foregroundStyle(
                LinearGradient(colors: accentColors, startPoint: .top, endPoint: .bottom)
            )
            .shadow(color: accentColors.first?.opacity(0.6) ?? .clear, radius: 10)
            .accessibilityHidden(true)
    }

    /// Title and subtitle. Compact cards are narrow, so their subtitle may wrap
    /// onto a second line instead of being cut off.
    private func labels(alignment: HorizontalAlignment, subtitleLines: Int) -> some View {
        VStack(alignment: alignment, spacing: 4) {
            Text(title)
                .font(.title2.bold())
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .foregroundStyle(.white)

            Text(subtitle)
                .font(.subheadline)
                .lineLimit(subtitleLines)
                .minimumScaleFactor(0.7)
                .multilineTextAlignment(alignment == .leading ? .leading : .center)
                .fixedSize(horizontal: false, vertical: true)
                .foregroundStyle(.white.opacity(0.55))
        }
    }
}
