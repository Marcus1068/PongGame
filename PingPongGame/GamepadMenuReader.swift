// GamepadMenuReader.swift
//
// Turns the inputs held on a controller, sampled every frame, into menu
// commands: a command fires when its input goes down, and held directions
// repeat after a short delay like a held arrow key.

import Foundation

/// Edge detection and key repeat for sampled controller input.
struct GamepadMenuReader {
    /// How long a direction must be held before it starts repeating.
    static let repeatDelay: TimeInterval = 0.4
    /// Time between repeats once a held direction repeats.
    static let repeatInterval: TimeInterval = 0.12

    private var previouslyHeld: Set<GamepadMenuCommand> = []
    private var nextRepeat: [GamepadMenuCommand: TimeInterval] = [:]

    /// Returns the commands to perform for the inputs held at `time`, in the
    /// order of `GamepadMenuCommand.allCases`.
    mutating func commands(held: Set<GamepadMenuCommand>, at time: TimeInterval) -> [GamepadMenuCommand] {
        var commands: [GamepadMenuCommand] = []
        for command in GamepadMenuCommand.allCases where held.contains(command) {
            if !previouslyHeld.contains(command) {
                commands.append(command)
                if command.repeatsWhileHeld {
                    nextRepeat[command] = time + Self.repeatDelay
                }
            } else if let due = nextRepeat[command], time >= due {
                commands.append(command)
                nextRepeat[command] = time + Self.repeatInterval
            }
        }
        for released in previouslyHeld.subtracting(held) {
            nextRepeat[released] = nil
        }
        previouslyHeld = held
        return commands
    }
}
