// AppLinks.swift
//
// Web addresses the app points to, kept in one place so the About screen and
// any future links stay in sync with the marketing website.

import Foundation

/// The pages on the PingPong Retro website.
enum AppLinks {
    /// The marketing website.
    static let website = link("https://marcus1068.github.io/PongGame/")
    /// Help, frequently asked questions and the way to report a problem.
    static let support = link("https://marcus1068.github.io/PongGame/support.html")
    /// The privacy policy.
    static let privacy = link("https://marcus1068.github.io/PongGame/privacy.html")

    /// Builds a URL from a fixed address. The addresses above are constants,
    /// so a failure is a programming error that unit tests catch immediately.
    private static func link(_ address: String) -> URL {
        guard let url = URL(string: address) else {
            preconditionFailure("Invalid fixed URL: \(address)")
        }
        return url
    }
}
