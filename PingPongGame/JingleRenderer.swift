// JingleRenderer.swift
//
// Synthesizes the jingle the winner screen plays: retro square and triangle
// waves, with a pink-noise crowd under the happy ones, so no sound file is
// bundled.

import AVFoundation

/// Renders a `WinnerJingle` into a one-shot audio buffer.
enum JingleRenderer {
    static let sampleRate: Double = 44_100
    /// How long the crowd cheers, when the jingle has one.
    static let crowdDuration: Double = 2.3
    /// Silence after the last note, so the buffer doesn't end on a click.
    static let tail: Double = 0.05

    /// How far the vibrato bends the pitch, in cents, once it has grown in.
    private static let vibratoDepth: Double = 25
    /// Vibrato speed in wobbles per second.
    private static let vibratoRate: Double = 6

    /// Length of the clip for a jingle.
    static func duration(of jingle: WinnerJingle) -> Double {
        let lastNote = jingle.notes.map(\.end).max() ?? 0
        return max(lastNote + tail, jingle.hasCrowd ? crowdDuration : 0)
    }

    /// Renders the jingle at the given volume.
    /// - Returns: The format and filled buffer, or `nil` if audio is unavailable.
    static func makeBuffer(
        for jingle: WinnerJingle,
        volume: Float
    ) -> (format: AVAudioFormat, buffer: AVAudioPCMBuffer)? {
        // Rounded so floating-point error can't cut off the last sample.
        let frameCount = AVAudioFrameCount((duration(of: jingle) * sampleRate).rounded())
        guard
            let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1),
            let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount),
            let data = buffer.floatChannelData?[0]
        else { return nil }
        buffer.frameLength = frameCount
        let samples = UnsafeMutableBufferPointer(start: data, count: Int(frameCount))
        samples.initialize(repeating: 0)

        if jingle.hasCrowd {
            addCrowd(to: samples)
        }
        for note in jingle.notes {
            add(note, level: jingle.volume, to: samples)
        }
        for index in samples.indices {
            samples[index] *= volume
        }
        return (format, buffer)
    }

    /// Mixes in the pink-noise crowd, fading it in and back out so the cheer
    /// starts softly and does not click or end abruptly.
    private static func addCrowd(to samples: UnsafeMutableBufferPointer<Float>) {
        var filter = PinkNoiseFilter()
        let frames = min(samples.count, Int(crowdDuration * sampleRate))
        for frame in 0 ..< frames {
            let time = Double(frame) / sampleRate
            let attack = Float(min(1, time / 0.3))
            let release = time > 1.7 ? Float(max(0, 1 - (time - 1.7) / 0.6)) : 1
            samples[frame] += filter.next(white: Float.random(in: -1 ... 1)) * attack * release * 0.48
        }
    }

    /// Mixes in one note. The phase is accumulated sample by sample so the
    /// vibrato can bend the pitch without breaking the wave.
    private static func add(_ note: JingleNote, level: Float, to samples: UnsafeMutableBufferPointer<Float>) {
        let firstFrame = Int(note.start * sampleRate)
        let lastFrame = min(samples.count, Int(note.end * sampleRate))
        guard firstFrame < lastFrame else { return }

        var phase = 0.0
        for frame in firstFrame ..< lastFrame {
            let localTime = Double(frame - firstFrame) / sampleRate
            var frequency = note.frequency
            if note.hasVibrato {
                // The wobble grows over the first half of the note.
                let depth = vibratoDepth * min(1, localTime / (note.length / 2))
                let cents = depth * sin(2 * .pi * vibratoRate * localTime)
                frequency *= pow(2, cents / 1200)
            }
            phase += 2 * .pi * frequency / sampleRate
            samples[frame] += wave(note.voice, phase: phase) * envelope(at: localTime, length: note.length) * level
        }
    }

    /// The waveform of a voice at a phase, scaled to the voice's level.
    private static func wave(_ voice: JingleNote.Voice, phase: Double) -> Float {
        let shape: Float = switch voice {
        // The sign of a sine is a square wave, which sounds like an arcade.
        case .lead, .harmony: sin(phase) >= 0 ? 1 : -1
        case .bass: Float(2 / Double.pi * asin(sin(phase)))
        }
        return shape * voice.level
    }

    /// A tiny attack and a release over the last third keep each note from
    /// clicking at its start or end.
    private static func envelope(at time: Double, length: Double) -> Float {
        let attack = 0.005
        let releaseStart = length * 0.65
        if time < attack {
            return Float(time / attack)
        }
        if time > releaseStart {
            return Float(max(0, 1 - (time - releaseStart) / (length - releaseStart)))
        }
        return 1
    }
}
