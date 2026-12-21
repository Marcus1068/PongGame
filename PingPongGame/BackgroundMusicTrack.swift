// BackgroundMusicTrack.swift
//
// The background loop as notes: eight bars of synthwave in A minor over the
// chords Am, F, C and G, two bars each, with bass, pads, an arpeggio and a
// light beat. BackgroundMusicRenderer turns it into sound.

import Foundation

/// The notes of the background loop.
nonisolated enum BackgroundMusicTrack {
    static let beatsPerMinute: Double = 104
    static let beatsPerBar = 4
    static let bars = 8

    /// The loop's length in beats and in seconds.
    static var totalBeats: Double { Double(bars * beatsPerBar) }
    static var duration: Double { totalBeats * secondsPerBeat }
    static var secondsPerBeat: Double { 60 / beatsPerMinute }

    /// One chord of the progression.
    struct Chord {
        /// The bass note.
        let root: Int
        /// Three pad notes, voiced close together so the chords flow.
        let pad: [Int]
        /// The notes the arpeggio cycles through.
        let arpeggio: [Int]
    }

    /// Am, F, C, G, each held for two bars.
    static let progression: [Chord] = [
        Chord(root: 45, pad: [57, 60, 64], arpeggio: [69, 72, 76]),
        Chord(root: 41, pad: [57, 60, 65], arpeggio: [69, 72, 77]),
        Chord(root: 48, pad: [55, 60, 64], arpeggio: [67, 72, 76]),
        Chord(root: 43, pad: [55, 59, 62], arpeggio: [67, 71, 74])
    ]

    /// Every note of the loop.
    static let notes: [BackgroundMusicNote] = {
        var notes: [BackgroundMusicNote] = []
        let barsPerChord = bars / progression.count
        let chordBeats = Double(barsPerChord * beatsPerBar)
        for (index, chord) in progression.enumerated() {
            let chordStart = Double(index) * chordBeats
            notes += pad(for: chord, start: chordStart, beats: chordBeats)
            notes += bass(for: chord, start: chordStart, beats: chordBeats)
            notes += arpeggio(for: chord, start: chordStart, beats: chordBeats)
        }
        notes += drums()
        return notes
    }()

    /// The chord held for its two bars. Pads overlap the next chord a little,
    /// so the change glides instead of stopping.
    private static func pad(for chord: Chord, start: Double, beats: Double) -> [BackgroundMusicNote] {
        chord.pad.map { BackgroundMusicNote(midi: $0, start: start, beats: beats + 0.5, voice: .pad) }
    }

    /// Eighth notes on the root, jumping up an octave on every fourth one.
    private static func bass(for chord: Chord, start: Double, beats: Double) -> [BackgroundMusicNote] {
        stride(from: 0, to: Int(beats * 2), by: 1).map { eighth in
            let midi = eighth % 4 == 3 ? chord.root + 12 : chord.root
            return BackgroundMusicNote(midi: midi, start: start + Double(eighth) / 2, beats: 0.45, voice: .bass)
        }
    }

    /// Sixteenth notes climbing up and down the chord.
    private static func arpeggio(for chord: Chord, start: Double, beats: Double) -> [BackgroundMusicNote] {
        let order = [0, 1, 2, 1]
        return stride(from: 0, to: Int(beats * 4), by: 1).map { sixteenth in
            let midi = chord.arpeggio[order[sixteenth % order.count]]
            return BackgroundMusicNote(midi: midi, start: start + Double(sixteenth) / 4, beats: 0.25, voice: .arpeggio)
        }
    }

    /// Kick on beats one and three, snare on two and four, hi-hat between.
    private static func drums() -> [BackgroundMusicNote] {
        var hits: [BackgroundMusicNote] = []
        for beat in 0 ..< Int(totalBeats) {
            let voice: BackgroundMusicNote.Voice = beat % 2 == 0 ? .kick : .snare
            hits.append(BackgroundMusicNote(midi: 0, start: Double(beat), beats: 0.5, voice: voice))
            hits.append(BackgroundMusicNote(midi: 0, start: Double(beat) + 0.5, beats: 0.12, voice: .hiHat))
        }
        return hits
    }
}
