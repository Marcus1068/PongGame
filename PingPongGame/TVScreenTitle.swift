// TVScreenTitle.swift
//
// Heading of a full-screen page on Apple TV. The pages hide the navigation
// bar there, whose title would stay put while the page scrolls under it, and
// show this heading at the top of their content instead.

import SwiftUI

/// Large neon heading at the top of an Apple TV page.
struct TVScreenTitle: View {
    let title: LocalizedStringKey

    init(_ title: LocalizedStringKey) {
        self.title = title
    }

    var body: some View {
        Text(title)
            .font(.system(.largeTitle, design: .rounded, weight: .bold))
            .foregroundStyle(
                LinearGradient(colors: [.cyan, .purple], startPoint: .leading, endPoint: .trailing)
            )
    }
}
