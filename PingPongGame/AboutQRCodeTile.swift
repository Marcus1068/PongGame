// AboutQRCodeTile.swift
//
// A scannable QR code with its page name, shown on the About screen on Apple
// TV in place of a link button.

import SwiftUI

/// A QR code for one web page, on a white card so phone cameras pick it up
/// against the dark screen.
struct AboutQRCodeTile: View {
    let title: LocalizedStringResource
    private let code: CGImage?

    init(title: LocalizedStringResource, destination: URL) {
        self.title = title
        // Made once here rather than on every redraw.
        code = QRCode.image(for: destination)
    }

    var body: some View {
        VStack(spacing: 12) {
            if let code {
                Image(decorative: code, scale: 1)
                    .interpolation(.none)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 180, height: 180)
                    .padding(14)
                    .background(.white, in: .rect(cornerRadius: 16))
            }
            // Small enough for the longest page name to fit in half the screen.
            Text(title)
                .font(.callout.bold())
                .foregroundStyle(.white)
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    AboutQRCodeTile(title: .aboutWebsiteButton, destination: AppLinks.website)
        .padding()
        .background(RetroSheetBackground())
        .preferredColorScheme(.dark)
}
