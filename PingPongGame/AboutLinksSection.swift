// AboutLinksSection.swift
//
// About screen section with buttons that open the website, the support page
// and the privacy policy in the browser.

import SwiftUI

/// Buttons that lead to the PingPong Retro website, support and privacy pages.
struct AboutLinksSection: View {
    var body: some View {
        AboutInfoSection(title: "Website & Support") {
            Text(.aboutLinksDetail)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            // Buttons wrap as whole buttons onto the next line when needed.
            ChipFlowLayout {
                AboutLinkButtons()
            }
        }
    }
}

#Preview {
    AboutLinksSection()
        .padding()
        .background(RetroSheetBackground())
        .preferredColorScheme(.dark)
}
