// ControllerConnectionMonitor.swift
//
// Watches for game controllers being connected, so the app can tell the
// player which one it recognized. Gamepads already connected at launch are
// announced too. The Siri Remote is left out: it is always there on Apple TV
// and isn't what players look for.

import GameController
import Observation

/// Publishes a notice for each gamepad that connects.
@MainActor
@Observable
final class ControllerConnectionMonitor {
    /// The message to show, or `nil` when none is showing.
    private(set) var notice: ControllerNotice?

    /// How long a notice stays on screen.
    static let noticeDuration: Duration = .seconds(3)

    @ObservationIgnored private var knownGamepads = Set<ObjectIdentifier>()
    @ObservationIgnored private var noticeCount = 0

    /// Announces connected gamepads until cancelled.
    func run() async {
        announceNewGamepads()
        let connections = NotificationCenter.default
            .notifications(named: .GCControllerDidConnect)
            .map { _ in () }
        for await _ in connections {
            announceNewGamepads()
        }
    }

    /// Hides `shown` unless a newer notice has replaced it meanwhile.
    func dismiss(_ shown: ControllerNotice) {
        if notice == shown {
            notice = nil
        }
    }

    private func announceNewGamepads() {
        let gamepads = GCController.controllers().filter { $0.extendedGamepad != nil }
        let current = Set(gamepads.map(ObjectIdentifier.init))
        // The last new one wins when several connect at once, such as at launch.
        if let newest = gamepads.last(where: { !knownGamepads.contains(ObjectIdentifier($0)) }) {
            noticeCount += 1
            notice = ControllerNotice(id: noticeCount, name: newest.vendorName ?? newest.productCategory)
        }
        knownGamepads = current
    }
}
