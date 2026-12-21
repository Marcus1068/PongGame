// WinnerJingle.swift
//
// The tunes the end-of-match screen plays: a fanfare when a player wins, a
// sad slide when the computer wins or an Endless run ends, and a brighter
// run when an Endless run sets a new record.

import Foundation

/// The jingle for one way a match or run can end.
enum WinnerJingle: Equatable {
    /// A player won.
    case victory
    /// The computer beat the single player.
    case defeat
    /// An Endless run beat the record.
    case endlessRecord
    /// An Endless run ended below the record. It is ordinary in practice, so
    /// it uses the defeat tune, only quieter.
    case endlessRunOver

    /// Picks the jingle for how a match or run ended.
    static func jingle(for winner: WinnerSide, mode: GameMode, endlessRun: EndlessRunResult?) -> WinnerJingle {
        switch mode {
        case .endless: endlessRun?.isNewRecord == true ? .endlessRecord : .endlessRunOver
        // In a one-player match the right side is the player.
        case .onePlayer: winner == .playerOne ? .victory : .defeat
        // Two players: someone at the table always won.
        case .twoPlayers: .victory
        }
    }

    /// Whether the crowd cheers under the tune.
    var hasCrowd: Bool {
        switch self {
        case .victory, .endlessRecord: true
        case .defeat, .endlessRunOver: false
        }
    }

    /// Volume of the tune relative to the others.
    var volume: Float {
        switch self {
        case .victory, .endlessRecord: 1
        // The square wave sits lower so the sad slide doesn't sound harsh.
        case .defeat: 0.6
        case .endlessRunOver: 0.4
        }
    }

    var notes: [JingleNote] {
        switch self {
        case .victory: Self.victoryNotes
        case .defeat, .endlessRunOver: Self.defeatNotes
        case .endlessRecord: Self.recordNotes
        }
    }

    /// A quick climb up the C major chord, then a short lift into a held
    /// two-voice C over a walking bass.
    private static let victoryNotes: [JingleNote] = [
        JingleNote(midi: 67, start: 0, length: 0.08),
        JingleNote(midi: 72, start: 0.09, length: 0.08),
        JingleNote(midi: 76, start: 0.18, length: 0.08),
        JingleNote(midi: 79, start: 0.27, length: 0.08),
        JingleNote(midi: 84, start: 0.36, length: 0.16),
        JingleNote(midi: 81, start: 0.56, length: 0.1),
        JingleNote(midi: 83, start: 0.68, length: 0.1),
        JingleNote(midi: 84, start: 0.8, length: 0.6),
        JingleNote(midi: 77, start: 0.56, length: 0.1, voice: .harmony),
        JingleNote(midi: 79, start: 0.68, length: 0.1, voice: .harmony),
        JingleNote(midi: 76, start: 0.8, length: 0.6, voice: .harmony),
        JingleNote(midi: 48, start: 0, length: 0.34, voice: .bass),
        JingleNote(midi: 53, start: 0.36, length: 0.18, voice: .bass),
        JingleNote(midi: 55, start: 0.56, length: 0.22, voice: .bass),
        JingleNote(midi: 48, start: 0.8, length: 0.6, voice: .bass)
    ]

    /// Three half steps down and a long, wavering last note.
    private static let defeatNotes: [JingleNote] = [
        JingleNote(midi: 67, start: 0, length: 0.34),
        JingleNote(midi: 66, start: 0.4, length: 0.34),
        JingleNote(midi: 65, start: 0.8, length: 0.34),
        JingleNote(midi: 64, start: 1.2, length: 1, hasVibrato: true)
    ]

    /// A fast scale up to a high C, two sparkling arpeggios, and a held
    /// high C with vibrato.
    private static let recordNotes: [JingleNote] = {
        let scale = [72, 74, 76, 77, 79, 81, 83].enumerated().map { index, midi in
            JingleNote(midi: midi, start: Double(index) * 0.05, length: 0.05)
        }
        let arpeggios = [84, 88, 91, 96, 84, 88, 91].enumerated().map { index, midi in
            JingleNote(midi: midi, start: 0.5 + Double(index) * 0.06 + (index >= 4 ? 0.02 : 0), length: 0.06)
        }
        return scale + [JingleNote(midi: 84, start: 0.35, length: 0.1)] + arpeggios + [
            JingleNote(midi: 96, start: 0.94, length: 0.55, hasVibrato: true),
            JingleNote(midi: 91, start: 0.94, length: 0.55, voice: .harmony),
            JingleNote(midi: 48, start: 0, length: 0.35, voice: .bass),
            JingleNote(midi: 55, start: 0.35, length: 0.4, voice: .bass),
            JingleNote(midi: 48, start: 0.94, length: 0.55, voice: .bass)
        ]
    }()
}
