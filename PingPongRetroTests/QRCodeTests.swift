// QRCodeTests.swift
//
// Checks the QR codes that stand in for links on the Apple TV About screen.

import CoreGraphics
import Testing
@testable import PingPongRetro

struct QRCodeTests {
    @Test func everyAboutLinkGetsASquareCode() throws {
        for url in [AppLinks.website, AppLinks.support, AppLinks.privacy] {
            let code = try #require(QRCode.image(for: url))
            #expect(code.width == code.height)
            // Even the smallest QR code is 21 modules across.
            #expect(code.width >= 21)
        }
    }

    @Test func longerAddressesNeedAtLeastAsLargeACode() throws {
        let website = try #require(QRCode.image(for: AppLinks.website))
        let support = try #require(QRCode.image(for: AppLinks.support))
        #expect(support.width >= website.width)
    }
}
