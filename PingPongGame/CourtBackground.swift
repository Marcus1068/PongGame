// CourtBackground.swift
//
// The backdrop behind the court. Every option stays faint and keeps the
// middle of the court calm, so the ball stays the brightest thing on screen.

import Foundation

/// What the scene draws behind the court lines, paddles and ball.
enum CourtBackground: String, CaseIterable, Codable, Identifiable {
    /// The theme's solid color and nothing else.
    case plain
    /// A faint border, center circle and service lines.
    case courtMarkings
    /// Scanlines and a vignette like an old tube monitor.
    case crtScreen
    /// A perspective floor whose lines glide slowly toward the player.
    case synthwaveGrid
    /// Ripples on paddle hits and a glow that grows with the rally.
    case reactiveGlow
    /// A few faint stars drifting past.
    case starfield

    /// The option new players start with.
    static let standard = CourtBackground.synthwaveGrid

    var id: String { rawValue }

    var title: String {
        switch self {
        case .plain: String(localized: .courtBackgroundPlainTitle)
        case .courtMarkings: String(localized: .courtBackgroundMarkingsTitle)
        case .crtScreen: String(localized: .courtBackgroundCRTTitle)
        case .synthwaveGrid: String(localized: .courtBackgroundGridTitle)
        case .reactiveGlow: String(localized: .courtBackgroundReactiveTitle)
        case .starfield: String(localized: .courtBackgroundStarfieldTitle)
        }
    }

    var detail: String {
        switch self {
        case .plain: String(localized: .courtBackgroundPlainDetail)
        case .courtMarkings: String(localized: .courtBackgroundMarkingsDetail)
        case .crtScreen: String(localized: .courtBackgroundCRTDetail)
        case .synthwaveGrid: String(localized: .courtBackgroundGridDetail)
        case .reactiveGlow: String(localized: .courtBackgroundReactiveDetail)
        case .starfield: String(localized: .courtBackgroundStarfieldDetail)
        }
    }

    /// Whether the backdrop moves on its own, so Reduce Motion holds it still.
    var drifts: Bool {
        switch self {
        case .synthwaveGrid, .starfield: true
        case .plain, .courtMarkings, .crtScreen, .reactiveGlow: false
        }
    }
}
