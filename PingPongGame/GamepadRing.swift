// GamepadRing.swift
//
// Shape of the ring drawn around a selected item that has no highlight of
// its own.

import Foundation

/// The outline drawn around a selected item.
enum GamepadRing {
    /// No ring; the item draws its own highlight.
    case none
    case capsule
    case circle
    case roundedRectangle(cornerRadius: CGFloat)
}
