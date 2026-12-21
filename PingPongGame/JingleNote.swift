// JingleNote.swift
//
// One note of a synthesized end-of-match jingle.

import Foundation

/// A note of a jingle, timed in seconds from the start of the clip.
struct JingleNote: Equatable {
    /// The instrument a note is played on.
    enum Voice: Equatable {
        /// The tune, a square wave that cuts through the crowd noise.
        case lead
        /// A quieter square wave that sounds a second note under the tune.
        case harmony
        /// A soft triangle wave an octave or two down.
        case bass

        /// Peak level of the voice before the jingle's own volume.
        var level: Float {
            switch self {
            case .lead: 0.16
            case .harmony: 0.07
            case .bass: 0.2
            }
        }
    }

    let frequency: Double
    let start: Double
    let length: Double
    var voice: Voice = .lead
    /// Whether the pitch wavers as the note is held, like a sung last note.
    var hasVibrato = false

    var end: Double { start + length }

    /// A note given by its MIDI number, where 69 is the A at 440 Hz and 60
    /// is middle C.
    init(midi: Int, start: Double, length: Double, voice: Voice = .lead, hasVibrato: Bool = false) {
        self.init(
            frequency: Self.frequency(midi: midi),
            start: start,
            length: length,
            voice: voice,
            hasVibrato: hasVibrato
        )
    }

    init(frequency: Double, start: Double, length: Double, voice: Voice = .lead, hasVibrato: Bool = false) {
        self.frequency = frequency
        self.start = start
        self.length = length
        self.voice = voice
        self.hasVibrato = hasVibrato
    }

    /// Equal-tempered pitch of a MIDI note number.
    static func frequency(midi: Int) -> Double {
        440 * pow(2, Double(midi - 69) / 12)
    }
}
