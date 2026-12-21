// ControllerRumble.swift
//
// Plays short vibrations on game controllers with haptics, such as a
// DualSense or an Xbox controller, through Core Haptics. Each controller gets
// its own haptic engine, created the first time it should vibrate.

import CoreHaptics
import GameController

/// Vibrates connected game controllers for match events.
final class ControllerRumble {
    private var engines: [ObjectIdentifier: CHHapticEngine] = [:]
    private var patterns: [ControllerRumbleEvent: CHHapticPattern] = [:]

    /// Plays the event's vibration on each controller that supports haptics.
    func play(_ event: ControllerRumbleEvent, on controllers: [GCController]) {
        forgetDisconnectedControllers()
        guard !controllers.isEmpty, let pattern = pattern(for: event) else { return }
        for controller in controllers {
            guard let engine = engine(for: controller) else { continue }
            do {
                try engine.makePlayer(with: pattern).start(atTime: CHHapticTimeImmediate)
            } catch {
                // A stopped or reset engine is built anew for the next event.
                engines[ObjectIdentifier(controller)] = nil
            }
        }
    }

    /// The controller's engine, or `nil` when it has no haptics.
    private func engine(for controller: GCController) -> CHHapticEngine? {
        let key = ObjectIdentifier(controller)
        if let engine = engines[key] { return engine }
        guard let haptics = controller.haptics, !haptics.supportedLocalities.isEmpty,
              let engine = haptics.createEngine(withLocality: .default) else { return nil }
        // The engine sleeps when idle and wakes for the next pattern by itself.
        engine.isAutoShutdownEnabled = true
        engine.start(completionHandler: nil)
        engines[key] = engine
        return engine
    }

    /// Drops the engines of controllers that are gone.
    private func forgetDisconnectedControllers() {
        guard !engines.isEmpty else { return }
        let connected = Set(GCController.controllers().map(ObjectIdentifier.init))
        engines = engines.filter { connected.contains($0.key) }
    }

    private func pattern(for event: ControllerRumbleEvent) -> CHHapticPattern? {
        if let pattern = patterns[event] { return pattern }
        let parameters = [
            CHHapticEventParameter(parameterID: .hapticIntensity, value: event.intensity),
            CHHapticEventParameter(parameterID: .hapticSharpness, value: event.sharpness)
        ]
        let hapticEvent = event.duration > 0
            ? CHHapticEvent(
                eventType: .hapticContinuous, parameters: parameters, relativeTime: 0, duration: event.duration
            )
            : CHHapticEvent(eventType: .hapticTransient, parameters: parameters, relativeTime: 0)
        guard let pattern = try? CHHapticPattern(events: [hapticEvent], parameters: []) else { return nil }
        patterns[event] = pattern
        return pattern
    }
}
