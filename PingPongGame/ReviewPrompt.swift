// ReviewPrompt.swift
//
// Decides when the app may ask for an App Store rating: only right after a
// good moment, once the player has played for a while, at most once per app
// version and with a long gap in between. The system shows the request at
// most three times a year on top of that.

import Foundation

/// The rules and the memory for asking players to rate the app.
struct ReviewPrompt {
    /// Finished matches or runs before the first request.
    static let minimumGamesPlayed = 5
    /// Days that must pass between two requests.
    static let minimumDaysBetweenRequests = 60
    /// Seconds the result screen is up before the request, so the moment
    /// sinks in and the request doesn't cover the headline right away.
    static let delay: Duration = .seconds(2.5)

    private static let lastVersionKey = "PingPongRetro.reviewPrompt.lastVersion"
    private static let lastDateKey = "PingPongRetro.reviewPrompt.lastDate"

    /// Where the last request is remembered; tests use an isolated suite.
    let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    /// Whether the end of this match is a good moment: beating the computer
    /// or setting a new Endless record. Two-player matches and losses never are.
    static func isGoodMoment(mode: GameMode, winner: WinnerSide, endlessRun: EndlessRunResult?) -> Bool {
        switch mode {
        case .onePlayer: winner == .playerOne
        case .endless: endlessRun?.isNewRecord == true
        case .twoPlayers: false
        }
    }

    /// Whether to ask now, given that this is a good moment.
    func shouldRequest(gamesPlayed: Int, appVersion: String, now: Date = .now) -> Bool {
        guard gamesPlayed >= Self.minimumGamesPlayed else { return false }
        guard defaults.string(forKey: Self.lastVersionKey) != appVersion else { return false }
        if let lastDate = defaults.object(forKey: Self.lastDateKey) as? Date {
            let gap = TimeInterval(Self.minimumDaysBetweenRequests) * 24 * 60 * 60
            guard now.timeIntervalSince(lastDate) >= gap else { return false }
        }
        return true
    }

    /// Remembers that the app asked, so it doesn't ask again too soon.
    func recordRequest(appVersion: String, now: Date = .now) {
        defaults.set(appVersion, forKey: Self.lastVersionKey)
        defaults.set(now, forKey: Self.lastDateKey)
    }
}
