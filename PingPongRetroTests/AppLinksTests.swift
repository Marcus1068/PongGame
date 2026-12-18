// AppLinksTests.swift
//
// Checks that the About screen's website links point to the right pages.

import Foundation
import Testing
@testable import PingPongRetro

struct AppLinksTests {
    @Test func linksUseHTTPSOnTheProjectWebsite() {
        for url in [AppLinks.website, AppLinks.support, AppLinks.privacy] {
            #expect(url.scheme == "https")
            #expect(url.host() == "marcus1068.github.io")
            #expect(url.path().hasPrefix("/PongGame/"))
        }
    }

    @Test func supportAndPrivacyOpenTheirOwnPages() {
        #expect(AppLinks.support.lastPathComponent == "support.html")
        #expect(AppLinks.privacy.lastPathComponent == "privacy.html")
    }
}
