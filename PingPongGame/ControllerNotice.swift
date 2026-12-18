// ControllerNotice.swift
//
// One "controller connected" message, shown briefly at the top of the screen.

import Foundation

/// Announces a newly connected gamepad by name.
struct ControllerNotice: Equatable, Identifiable {
    /// Increases with every notice, so the same controller reconnecting
    /// shows the message again.
    let id: Int
    /// The controller's name, such as "DualSense Wireless Controller".
    let name: String
}
