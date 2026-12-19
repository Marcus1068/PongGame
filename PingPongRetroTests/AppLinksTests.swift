// AppLinksTests.swift
//
// Checks that the About screen's website links point to the right pages, in
// German for a German app and in English otherwise.

import Foundation
import Testing
@testable import PingPongRetro

struct AppLinksTests {
    private let base = "https://marcus1068.github.io/PongGame/"

    @Test(arguments: ["en", "de", "fr"])
    func linksUseHTTPSOnTheProjectWebsite(language: String) {
        let links = [
            AppLinks.website(language: language),
            AppLinks.support(language: language),
            AppLinks.privacy(language: language)
        ]
        for url in links {
            #expect(url.scheme == "https")
            #expect(url.host() == "marcus1068.github.io")
            #expect(url.path().hasPrefix("/PongGame/"))
        }
    }

    @Test func supportAndPrivacyOpenTheirOwnPages() {
        #expect(AppLinks.support(language: "en").lastPathComponent == "support.html")
        #expect(AppLinks.privacy(language: "en").lastPathComponent == "privacy.html")
    }

    @Test func englishOpensTheEnglishPages() {
        #expect(AppLinks.website(language: "en").absoluteString == base)
        #expect(AppLinks.support(language: "en").absoluteString == base + "support.html")
        #expect(AppLinks.privacy(language: "en").absoluteString == base + "privacy.html")
    }

    @Test func germanOpensTheGermanPages() {
        #expect(AppLinks.website(language: "de").absoluteString == base + "de/")
        #expect(AppLinks.support(language: "de").absoluteString == base + "de/support.html")
        #expect(AppLinks.privacy(language: "de").absoluteString == base + "de/privacy.html")
    }

    @Test(arguments: ["de-AT", "de-CH", "de_DE"])
    func regionalGermanAlsoOpensTheGermanPages(language: String) {
        #expect(AppLinks.folder(for: language) == "de/")
    }

    @Test(arguments: ["es", "fr", "it", "en-GB"])
    func languagesWithoutPagesFallBackToEnglish(language: String) {
        #expect(AppLinks.folder(for: language).isEmpty)
        #expect(AppLinks.support(language: language).absoluteString == base + "support.html")
    }

    @Test func everyWebsiteLanguageHasPagesInTheDocsFolder() throws {
        let docs = URL(filePath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .appending(path: "docs")
        for language in AppLinks.websiteLanguages {
            for page in ["index.html", "support.html", "privacy.html"] {
                let file = docs.appending(path: language).appending(path: page)
                #expect(FileManager.default.fileExists(atPath: file.path()), "Missing \(language)/\(page)")
            }
        }
    }
}
