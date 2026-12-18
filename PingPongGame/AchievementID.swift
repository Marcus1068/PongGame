// AchievementID.swift
//
// Achievement identifiers.

import Foundation

/// Achievement identifiers used for persistence and player-facing unlock UI.
enum AchievementID: String, CaseIterable, Codable, Identifiable {
    case firstVictory
    // Saved progress stores this raw value, so it must not change.
    case longRally = "rallyMaster"
    case speedJunkie
    case tactician
    case marathon
    case collector

    var id: String { rawValue }

    var title: String {
        switch self {
        case .firstVictory: String(localized: "First Victory")
        case .longRally: String(localized: "Rally Master")
        case .speedJunkie: String(localized: "Speed Junkie")
        case .tactician: String(localized: "Tactician")
        case .marathon: String(localized: "Marathon Match")
        case .collector: String(localized: "Collector")
        }
    }

    var detail: String {
        switch self {
        case .firstVictory: String(localized: "Win your first match.")
        case .longRally: String(localized: "Reach a 12-hit rally.")
        case .speedJunkie: String(localized: "Trigger three speed boosts in one match.")
        case .tactician: String(localized: "Win with power-ups disabled.")
        case .marathon: String(localized: "Finish a timed match that reaches overtime.")
        case .collector: String(localized: "Collect all power-up types.")
        }
    }
}
