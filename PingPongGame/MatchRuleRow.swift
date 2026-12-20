// MatchRuleRow.swift
//
// One line of the start screen's rules summary: an icon in the title's
// cyan-to-purple gradient and the rule. A fixed icon column keeps the rows
// flush with each other, whatever the width of each symbol.

import SwiftUI

/// Icon and text of one current match rule.
struct MatchRuleRow: View {
    let text: String
    let systemImage: String

    /// Width of the icon column, so every row's text starts at the same edge.
    @ScaledMetric(relativeTo: .subheadline) private var iconWidth: CGFloat = 22

    var body: some View {
        Label {
            Text(text)
                .foregroundStyle(.white.opacity(0.85))
        } icon: {
            Image(systemName: systemImage)
                .foregroundStyle(
                    LinearGradient(colors: [.cyan, .purple], startPoint: .top, endPoint: .bottom)
                )
                .frame(width: iconWidth)
        }
    }
}
