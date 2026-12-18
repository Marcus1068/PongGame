// PowerUpType.swift
//
// Power-up variants.

import Foundation

/// Power-up variants that can temporarily alter paddle or ball behavior.
enum PowerUpType: String, CaseIterable, Codable, Identifiable {
    case paddleExpand
    case slowMotion
    case curveShot

    var id: String { rawValue }

    var title: String {
        switch self {
        case .paddleExpand: String(localized: "Paddle Boost")
        case .slowMotion: String(localized: "Slow Ball")
        case .curveShot: String(localized: "Curve Shot")
        }
    }

    var symbolName: String {
        switch self {
        case .paddleExpand: "rectangle.expand.vertical"
        case .slowMotion: "tortoise.fill"
        case .curveShot: "arrow.trianglehead.2.clockwise.rotate.90"
        }
    }

    var detail: String {
        switch self {
        case .paddleExpand: String(localized: "Temporarily increases the collector's paddle height.")
        case .slowMotion: String(localized: "Temporarily slows the ball so rallies reset their pace.")
        case .curveShot: String(localized: "Adds extra spin to the next paddle deflection.")
        }
    }
}
