// RGBColor.swift
//
// A color as plain sRGB components, so the scene can blend two theme colors
// and tests can compare the result.

import SpriteKit

/// An opaque sRGB color as plain components.
struct RGBColor: Equatable {
    var red: CGFloat
    var green: CGFloat
    var blue: CGFloat

    /// The color `fraction` of the way from this color to `other`, with
    /// `fraction` clamped to 0...1.
    func mixed(with other: RGBColor, by fraction: CGFloat) -> RGBColor {
        let amount = min(max(fraction, 0), 1)
        // Weighting both ends returns each color exactly at 0 and 1.
        return RGBColor(
            red: red * (1 - amount) + other.red * amount,
            green: green * (1 - amount) + other.green * amount,
            blue: blue * (1 - amount) + other.blue * amount
        )
    }

    var skColor: SKColor {
        SKColor(red: red, green: green, blue: blue, alpha: 1)
    }
}
