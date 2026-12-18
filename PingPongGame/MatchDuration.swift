// MatchDuration.swift
//
// Match clock presets.

import Foundation

/// Match clock presets, including the untimed score-only mode.
enum MatchDuration: String, CaseIterable, Codable, Identifiable {
    case scoreOnly
    case oneMinute
    case threeMinutes
    case fiveMinutes

    var id: String { rawValue }

    var title: String {
        switch self {
        case .scoreOnly: String(localized: "Score Only")
        case .oneMinute: String(localized: "1 Minute")
        case .threeMinutes: String(localized: "3 Minutes")
        case .fiveMinutes: String(localized: "5 Minutes")
        }
    }

    /// Length of the timed round, or `nil` when scoring alone determines the winner.
    var seconds: TimeInterval? {
        switch self {
        case .scoreOnly: nil
        case .oneMinute: 60
        case .threeMinutes: 180
        case .fiveMinutes: 300
        }
    }
}
