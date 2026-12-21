// BackgroundMusicRenderer.swift
//
// Synthesizes the background loop from BackgroundMusicTrack, so no music file
// is bundled. Notes that ring past the end of the loop wrap around to its
// start, so the loop repeats without a gap or a click.

import AVFoundation

/// Renders the background loop into samples and audio buffers.
nonisolated enum BackgroundMusicRenderer {
    static let sampleRate: Double = 44_100

    /// The whole loop as mono samples between -1 and 1. Rendering takes a
    /// moment, so call it off the main actor.
    static func render(sampleRate: Double = sampleRate) -> [Float] {
        let count = Int((BackgroundMusicTrack.duration * sampleRate).rounded())
        var samples = [Float](repeating: 0, count: count)
        var noise = MusicNoiseGenerator()
        let secondsPerBeat = BackgroundMusicTrack.secondsPerBeat
        for note in BackgroundMusicTrack.notes {
            let start = Int((note.start * secondsPerBeat * sampleRate).rounded())
            let length = note.beats * secondsPerBeat
            let tail = note.voice.isDrum ? 0 : release(of: note.voice)
            let frames = Int(((length + tail) * sampleRate).rounded())
            var voice = VoiceState(noise: noise, sampleRate: sampleRate)
            for offset in 0 ..< frames {
                let time = Double(offset) / sampleRate
                let value = sample(of: note, at: time, length: length, state: &voice)
                samples[(start + offset) % count] += value * note.voice.level
            }
            noise = voice.noise
        }
        // A gentle limiter keeps loud moments from clipping.
        return samples.map { tanh($0) }
    }

    /// Wraps samples into a buffer the audio engine can loop.
    static func makeBuffer(from samples: [Float], sampleRate: Double = sampleRate) -> AVAudioPCMBuffer? {
        guard
            let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1),
            let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(samples.count)),
            let data = buffer.floatChannelData?[0]
        else { return nil }
        buffer.frameLength = AVAudioFrameCount(samples.count)
        for (index, value) in samples.enumerated() {
            data[index] = value
        }
        return buffer
    }

    // MARK: - Voices

    /// Seconds a voice keeps sounding after its note ends.
    private static func release(of voice: BackgroundMusicNote.Voice) -> Double {
        switch voice {
        case .pad: 0.6
        case .bass: 0.05
        case .arpeggio: 0.08
        case .kick, .snare, .hiHat: 0
        }
    }

    /// What a note carries from one sample to the next.
    struct VoiceState {
        /// The oscillator's position in its wave, in radians.
        var phase = 0.0
        var noise: MusicNoiseGenerator
        let sampleRate: Double
    }

    /// One sample of a note, `time` seconds after it starts.
    private static func sample(
        of note: BackgroundMusicNote,
        at time: Double,
        length: Double,
        state: inout VoiceState
    ) -> Float {
        let sampleRate = state.sampleRate
        switch note.voice {
        case .bass:
            state.phase += 2 * .pi * note.frequency / sampleRate
            // A soft sawtooth from its first three harmonics.
            let wave = sin(state.phase) + sin(2 * state.phase) / 2 + sin(3 * state.phase) / 3
            return Float(wave * 0.6) * envelope(at: time, length: length, attack: 0.005, release: 0.05)
        case .pad:
            state.phase += 2 * .pi * note.frequency / sampleRate
            // Two triangle waves a few cents apart shimmer against each other.
            let detune = pow(2, 7.0 / 1200)
            let wave = triangle(state.phase) + triangle(state.phase * detune)
            return Float(wave / 2) * envelope(at: time, length: length, attack: 0.5, release: 0.6)
        case .arpeggio:
            state.phase += 2 * .pi * note.frequency / sampleRate
            // A rounded square from odd harmonics, plucked short.
            let wave = sin(state.phase) + sin(3 * state.phase) / 3 + sin(5 * state.phase) / 5
            let pluck = exp(-time / 0.09)
            return Float(wave * pluck) * envelope(at: time, length: length, attack: 0.003, release: 0.08)
        case .kick:
            // A sine that drops from a thump to a low boom.
            let frequency = 45 + 75 * exp(-time / 0.03)
            state.phase += 2 * .pi * frequency / sampleRate
            return Float(sin(state.phase) * exp(-time / 0.12)) * fadeOut(at: time, length: length)
        case .snare:
            state.phase += 2 * .pi * 190 / sampleRate
            let body = sin(state.phase) * exp(-time / 0.05)
            let rattle = Double(state.noise.next()) * exp(-time / 0.08)
            return Float(body * 0.5 + rattle) * fadeOut(at: time, length: length)
        case .hiHat:
            return state.noise.nextBright() * Float(exp(-time / 0.02)) * fadeOut(at: time, length: length)
        }
    }

    /// A triangle wave between -1 and 1.
    private static func triangle(_ phase: Double) -> Double {
        2 / .pi * asin(sin(phase))
    }

    /// Rises over `attack`, holds, and falls over `release` after the note ends.
    private static func envelope(at time: Double, length: Double, attack: Double, release: Double) -> Float {
        if time < attack {
            return Float(time / attack)
        }
        if time > length {
            return Float(max(0, 1 - (time - length) / release))
        }
        return 1
    }

    /// Ends a drum hit with a short fade, so it never stops on a click.
    private static func fadeOut(at time: Double, length: Double) -> Float {
        let fade = 0.01
        return Float(min(1, max(0, (length - time) / fade)))
    }
}
