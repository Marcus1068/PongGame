// AboutLinkButtons.swift
//
// The three website buttons of the About screen. The body is a list of
// buttons, so the surrounding layout decides how they are arranged.

import SwiftUI

/// Website, support and privacy buttons, laid out by the enclosing layout.
struct AboutLinkButtons: View {
    var body: some View {
        AboutLinkButton(title: .aboutWebsiteButton, symbol: "globe", destination: AppLinks.website)
        AboutLinkButton(title: .aboutSupportButton, symbol: "questionmark.bubble", destination: AppLinks.support)
        AboutLinkButton(title: .aboutPrivacyButton, symbol: "hand.raised", destination: AppLinks.privacy)
    }
}
