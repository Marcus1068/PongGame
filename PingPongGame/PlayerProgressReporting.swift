// PlayerProgressReporting.swift
//
// Something that mirrors the saved progress elsewhere, such as Game Center.

import Foundation

/// Receives the player's progress every time it is saved.
protocol PlayerProgressReporting: AnyObject {
    func report(_ progress: PlayerProgress)
}
