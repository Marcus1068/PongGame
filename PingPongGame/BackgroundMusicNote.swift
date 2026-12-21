// BackgroundMusicNote.swift
//
// One note or drum hit of the background music loop, timed in beats.

import Foundation

/// A note or drum hit of the background loop.
nonisolated struct BackgroundMusicNote: Equatable, Sendable {
    /// The instrument that plays a note.
    enum Voice: Equatable, Sendable {
        /// Low eighth notes on the chord's root.
        case bass
        /// Soft held chords.
        case pad
        /// Quick plucked chord tones on top.
        case arpeggio
        case kick
        case snare
        case hiHat

        /// Peak level before the music volume.
        var level: Float {
            switch self {
            case .bass: 0.3
            case .pad: 0.07
            case .arpeggio: 0.07
            case .kick: 0.45
            case .snare: 0.16
            case .hiHat: 0.05
            }
        }

        /// Whether the voice is a drum, which has no pitch of its own.
        var isDrum: Bool {
            switch self {
            case .kick, .snare, .hiHat: true
            case .bass, .pad, .arpeggio: false
            }
        }
    }

    /// MIDI note number, where 69 is the A at 440 Hz. Ignored for drums.
    let midi: Int
    /// Beat the note starts on, counted from the start of the loop.
    let start: Double
    /// Length in beats.
    let beats: Double
    let voice: Voice

    /// The pitch in hertz.
    var frequency: Double {
        440 * pow(2, Double(midi - 69) / 12)
    }
}
