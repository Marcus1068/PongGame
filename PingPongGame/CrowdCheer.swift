// CrowdCheer.swift
//
// Synthesizes the short celebration played on the winner screen: a pink-noise
// crowd bed with a square-wave fanfare on top, so no sound file is bundled.

import AVFoundation

/// Builds the one-shot audio buffer for the winner celebration.
enum CrowdCheer {
    static let sampleRate: Double = 44_100
    static let duration: Double = 2.3

    /// One note of the fanfare, timed in seconds from the start of the clip.
    struct FanfareNote {
        let frequency: Double
        let start: Double
        let length: Double
    }

    /// A short ascending sting layered on top of the crowd noise so the win
    /// screen feels more triumphant than static.
    static let fanfare: [FanfareNote] = [
        FanfareNote(frequency: 523.25, start: 0.05, length: 0.08),
        FanfareNote(frequency: 659.25, start: 0.15, length: 0.08),
        FanfareNote(frequency: 783.99, start: 0.25, length: 0.08),
        FanfareNote(frequency: 1046.5, start: 0.35, length: 0.18),
        FanfareNote(frequency: 1318.5, start: 0.55, length: 0.34)
    ]

    /// Paul Kellet-style filter that turns white noise into a warmer pink-noise
    /// crowd bed. Each stage is a leaky integrator with its own feedback and gain.
    struct PinkNoiseFilter {
        private static let feedback: [Float] = [0.99886, 0.99332, 0.96900, 0.86650, 0.55, -0.7616]
        private static let gains: [Float] = [0.0555179, 0.0750759, 0.1538520, 0.3104856, 0.5329522, -0.016898]
        private var stages = [Float](repeating: 0, count: 6)

        /// Filters one white-noise sample and returns the pink-noise sample.
        mutating func next(white: Float) -> Float {
            var sum: Float = 0
            for index in stages.indices {
                stages[index] = Self.feedback[index] * stages[index] + white * Self.gains[index]
                sum += stages[index]
            }
            return (sum + white * 0.115926 + white * 0.5362) * 0.11
        }
    }

    /// Renders the full celebration at the given volume.
    /// - Returns: The format and filled buffer, or `nil` if audio is unavailable.
    static func makeBuffer(volume: Float) -> (format: AVAudioFormat, buffer: AVAudioPCMBuffer)? {
        let frameCount = AVAudioFrameCount(duration * sampleRate)
        guard
            let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1),
            let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount),
            let data = buffer.floatChannelData?[0]
        else { return nil }
        buffer.frameLength = frameCount

        var filter = PinkNoiseFilter()
        for frame in 0 ..< Int(frameCount) {
            let time = Double(frame) / sampleRate
            let pink = filter.next(white: Float.random(in: -1 ... 1))
            data[frame] = (crowd(pink, at: time) + melody(at: time)) * volume
        }
        return (format, buffer)
    }

    /// Fades the crowd in and back out so the cheer starts softly and does
    /// not click or end abruptly.
    private static func crowd(_ pink: Float, at time: Double) -> Float {
        let attack = Float(min(1, time / 0.3))
        let release = time > 1.7 ? Float(max(0, 1 - (time - 1.7) / 0.6)) : 1
        return pink * attack * release * 0.48
    }

    /// Sums the fanfare notes sounding at `time`. A square wave cuts through
    /// the noise bed clearly, while a tiny envelope keeps each note from clicking.
    private static func melody(at time: Double) -> Float {
        var melody: Float = 0
        for note in fanfare where time >= note.start && time < note.start + note.length {
            let localTime = time - note.start
            let wave: Float = sin(2 * .pi * note.frequency * time) >= 0 ? 0.16 : -0.16
            let attackTime = 0.005
            let releaseStart = note.length * 0.65
            var envelope: Float = 1
            if localTime < attackTime {
                envelope = Float(localTime / attackTime)
            } else if localTime > releaseStart {
                envelope = Float(max(0, 1 - (localTime - releaseStart) / (note.length - releaseStart)))
            }
            melody += wave * envelope
        }
        return melody
    }
}
