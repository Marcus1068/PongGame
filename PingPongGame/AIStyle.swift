// AIStyle.swift
//
// AI play style presets.

import Foundation

/// High-level AI behavior presets that shape how the computer approaches rallies.
enum AIStyle: String, CaseIterable, Codable, Identifiable {
    case balanced
    case defensive
    case aggressive
    case mirror

    var id: String { rawValue }

    var title: String {
        switch self {
        case .balanced: String(localized: "Balanced")
        case .defensive: String(localized: "Defensive")
        case .aggressive: String(localized: "Aggressive")
        case .mirror: String(localized: "Mirror")
        }
    }
}
