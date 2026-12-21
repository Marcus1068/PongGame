// VisualTheme.swift
//
// Visual themes shared by the SwiftUI menus and the SpriteKit scene.

import Foundation
import SwiftUI
import SpriteKit

/// Visual theme palette shared by the SwiftUI menus and the SpriteKit game scene.
enum VisualTheme: String, CaseIterable, Codable, Identifiable {
    case synthwave
    case retroGreenCRT
    case amberMonitor
    case minimalMono

    var id: String { rawValue }

    var title: String {
        switch self {
        case .synthwave: String(localized: "Synthwave")
        case .retroGreenCRT: String(localized: "Retro Green CRT")
        case .amberMonitor: String(localized: "Amber Monitor")
        case .minimalMono: String(localized: "Minimal Mono")
        }
    }

    var detail: String {
        switch self {
        case .synthwave: String(localized: "Classic neon blues and magentas with bright arcade highlights.")
        case .retroGreenCRT: String(localized: "Phosphor greens, strong contrast, and a terminal-style glow.")
        case .amberMonitor: String(localized: "Warm amber tones inspired by vintage monochrome monitors.")
        case .minimalMono: String(localized: "Clean black-and-white visuals with glow and trails stripped back.")
        }
    }

    var previewGradientColors: [Color] {
        switch self {
        case .synthwave:
            [.cyan.opacity(0.35), .purple.opacity(0.3)]
        case .retroGreenCRT:
            [Color(red: 0.08, green: 0.35, blue: 0.18), Color(red: 0.32, green: 0.86, blue: 0.45).opacity(0.28)]
        case .amberMonitor:
            [Color(red: 0.44, green: 0.24, blue: 0.08), Color(red: 0.95, green: 0.68, blue: 0.28).opacity(0.28)]
        case .minimalMono:
            [.white.opacity(0.18), .black.opacity(0.22)]
        }
    }

    var playerColor: Color {
        switch self {
        case .synthwave: .cyan
        case .retroGreenCRT: Color(red: 0.45, green: 1.0, blue: 0.58)
        case .amberMonitor: Color(red: 1.0, green: 0.72, blue: 0.28)
        case .minimalMono: .white
        }
    }

    var opponentColor: Color {
        switch self {
        case .synthwave: .purple
        case .retroGreenCRT: Color(red: 0.78, green: 1.0, blue: 0.48)
        case .amberMonitor: Color(red: 1.0, green: 0.84, blue: 0.52)
        case .minimalMono: .white
        }
    }

    var sceneBackgroundColor: SKColor {
        switch self {
        case .synthwave:
            SKColor(red: 0.05, green: 0.05, blue: 0.15, alpha: 1)
        case .retroGreenCRT:
            SKColor(red: 0.03, green: 0.09, blue: 0.05, alpha: 1)
        case .amberMonitor:
            SKColor(red: 0.11, green: 0.07, blue: 0.02, alpha: 1)
        case .minimalMono:
            .black
        }
    }

    var scenePlayerColor: SKColor {
        switch self {
        case .synthwave: .cyan
        case .retroGreenCRT: SKColor(red: 0.45, green: 1.0, blue: 0.58, alpha: 1)
        case .amberMonitor: SKColor(red: 1.0, green: 0.72, blue: 0.28, alpha: 1)
        case .minimalMono: .white
        }
    }

    var sceneOpponentColor: SKColor {
        switch self {
        case .synthwave: .magenta
        case .retroGreenCRT: SKColor(red: 0.78, green: 1.0, blue: 0.48, alpha: 1)
        case .amberMonitor: SKColor(red: 1.0, green: 0.84, blue: 0.52, alpha: 1)
        case .minimalMono: .white
        }
    }

    var sceneBallStrokeColor: SKColor {
        switch self {
        case .synthwave: .cyan
        case .retroGreenCRT: SKColor(red: 0.74, green: 1.0, blue: 0.82, alpha: 1)
        case .amberMonitor: SKColor(red: 1.0, green: 0.86, blue: 0.58, alpha: 1)
        case .minimalMono: .white
        }
    }

    /// Color of the ball's afterimages at serve speed.
    var ballTrailColor: RGBColor {
        switch self {
        case .synthwave: RGBColor(red: 0, green: 1, blue: 1)
        case .retroGreenCRT: RGBColor(red: 0.45, green: 1.0, blue: 0.58)
        case .amberMonitor: RGBColor(red: 1.0, green: 0.74, blue: 0.32)
        case .minimalMono: RGBColor(red: 1, green: 1, blue: 1)
        }
    }

    /// Warmer color the afterimages turn as rally speed boosts stack up, so
    /// the trail shows the ball's speed. Minimal Mono stays white and only
    /// grows more opaque.
    var ballTrailBoostColor: RGBColor {
        switch self {
        case .synthwave: RGBColor(red: 1.0, green: 0.3, blue: 0.75)
        case .retroGreenCRT: RGBColor(red: 0.92, green: 1.0, blue: 0.45)
        case .amberMonitor: RGBColor(red: 1.0, green: 0.38, blue: 0.15)
        case .minimalMono: RGBColor(red: 1, green: 1, blue: 1)
        }
    }

    /// Afterimage color for a trail `boostProgress` of the way (0...1) from
    /// serve speed to the fastest rally.
    func ballTrailColor(boostProgress: CGFloat) -> RGBColor {
        ballTrailColor.mixed(with: ballTrailBoostColor, by: boostProgress)
    }

    var sceneCenterLineColor: SKColor {
        switch self {
        case .synthwave, .minimalMono:
            .white
        case .retroGreenCRT:
            SKColor(red: 0.76, green: 1.0, blue: 0.76, alpha: 1)
        case .amberMonitor:
            SKColor(red: 1.0, green: 0.88, blue: 0.62, alpha: 1)
        }
    }

    var centerLineOpacity: CGFloat {
        switch self {
        case .minimalMono: 0.5
        case .retroGreenCRT, .amberMonitor: 0.38
        case .synthwave: 0.3
        }
    }

    var scenePowerUpColor: SKColor {
        switch self {
        case .synthwave: .orange
        case .retroGreenCRT: SKColor(red: 0.8, green: 1.0, blue: 0.52, alpha: 1)
        case .amberMonitor: SKColor(red: 1.0, green: 0.78, blue: 0.34, alpha: 1)
        case .minimalMono: .white
        }
    }

    var speedBoostTextColor: SKColor {
        switch self {
        case .minimalMono, .retroGreenCRT, .amberMonitor:
            .black
        case .synthwave:
            .white
        }
    }

    var speedBoostBackgroundColor: SKColor {
        switch self {
        case .synthwave:
            // Violet instead of yellow: it matches the cyan/magenta palette and
            // keeps the white banner text readable.
            SKColor(red: 0.55, green: 0.2, blue: 0.95, alpha: 1)
        case .retroGreenCRT:
            SKColor(red: 0.76, green: 1.0, blue: 0.56, alpha: 1)
        case .amberMonitor:
            SKColor(red: 1.0, green: 0.8, blue: 0.4, alpha: 1)
        case .minimalMono:
            .white
        }
    }

    var showsGlow: Bool {
        self != .minimalMono
    }

    /// Opacity of the afterimage right behind the ball. Minimal Mono keeps a
    /// faint trail, since it helps to follow a fast ball in every theme.
    var ballTrailOpacity: CGFloat {
        switch self {
        case .synthwave: 0.55
        case .retroGreenCRT, .amberMonitor: 0.5
        case .minimalMono: 0.3
        }
    }
}
