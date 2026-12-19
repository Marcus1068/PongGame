// AppLinks.swift
//
// Web addresses the app points to, kept in one place so the About screen and
// any future links stay in sync with the marketing website. The website has
// German pages under `de/`; every other language gets the English pages.

import Foundation

/// The pages on the PingPong Retro website, in the language the app shows.
enum AppLinks {
    /// The website's English home page; translated pages live in a folder
    /// named after their language code.
    static let baseAddress = "https://marcus1068.github.io/PongGame/"
    /// Languages the website has its own pages for, besides English.
    static let websiteLanguages: Set<String> = ["de"]

    /// The marketing website.
    static let website = website(language: appLanguage)
    /// Help, frequently asked questions and the way to report a problem.
    static let support = support(language: appLanguage)
    /// The privacy policy.
    static let privacy = privacy(language: appLanguage)

    /// The language the app's interface is shown in, such as `de` or `en`.
    static var appLanguage: String {
        Bundle.main.preferredLocalizations.first ?? "en"
    }

    /// The marketing website in `language`, or in English if it has no
    /// pages in that language.
    static func website(language: String) -> URL {
        link(page: "", language: language)
    }

    /// The support page in `language`, or in English.
    static func support(language: String) -> URL {
        link(page: "support.html", language: language)
    }

    /// The privacy policy in `language`, or in English.
    static func privacy(language: String) -> URL {
        link(page: "privacy.html", language: language)
    }

    /// The folder for `language`, such as `de/`, or an empty string for the
    /// English pages. Accepts plain codes and regional ones like `de-AT`.
    static func folder(for language: String) -> String {
        let code = Locale.Language(identifier: language).languageCode?.identifier ?? language
        return websiteLanguages.contains(code) ? "\(code)/" : ""
    }

    /// Builds a page address. The parts are fixed, so a failure is a
    /// programming error that unit tests catch immediately.
    private static func link(page: String, language: String) -> URL {
        let address = baseAddress + folder(for: language) + page
        guard let url = URL(string: address) else {
            preconditionFailure("Invalid fixed URL: \(address)")
        }
        return url
    }
}
