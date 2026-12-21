// AboutLinksSection.swift
//
// About screen section that leads to the website, the support page and the
// privacy policy: buttons that open the browser, or on Apple TV, which has
// no browser, QR codes to scan with a phone.

import SwiftUI

/// Buttons or QR codes that lead to the PingPong Retro website, support and
/// privacy pages.
struct AboutLinksSection: View {
    var body: some View {
        AboutInfoSection(title: "Website & Support") {
            #if os(tvOS)
            VStack(alignment: .leading, spacing: 6) {
                Text(.aboutLinksDetailTV)
                    // Wraps in the narrow column instead of being cut off.
                    .fixedSize(horizontal: false, vertical: true)
                // The address is the same in every language.
                Text(verbatim: "marcus1068.github.io/PongGame")
                    .foregroundStyle(.cyan)
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)

            // Each code gets an equal share of the card's width.
            HStack(alignment: .top, spacing: 12) {
                AboutQRCodeTile(title: .aboutWebsiteButton, destination: AppLinks.website)
                    .frame(maxWidth: .infinity)
                AboutQRCodeTile(title: .aboutSupportButton, destination: AppLinks.support)
                    .frame(maxWidth: .infinity)
                AboutQRCodeTile(title: .aboutPrivacyButton, destination: AppLinks.privacy)
                    .frame(maxWidth: .infinity)
            }
            #else
            Text(.aboutLinksDetail)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            // Buttons wrap as whole buttons onto the next line when needed.
            ChipFlowLayout {
                AboutLinkButtons()
            }
            #endif
        }
    }
}

#Preview {
    AboutLinksSection()
        .padding()
        .background(RetroSheetBackground())
        .preferredColorScheme(.dark)
}
