//
//  BackgroundMusicTests.swift
//  PingPongRetroTests
//
//  Tests for the background loop: when it plays, what it contains, and
//  that it repeats without a gap.
//

import AVFoundation
import Foundation
import Testing
@testable import PingPongRetro

@MainActor
struct BackgroundMusicTests {
    // MARK: - When it plays

    @Test func musicPlaysOnlyDuringAMatch() {
        #expect(BackgroundMusicPolicy.action(for: .playing, isEnabled: true) == .play)
        #expect(BackgroundMusicPolicy.action(for: .paused, isEnabled: true) == .pause)
        #expect(BackgroundMusicPolicy.action(for: .replaying, isEnabled: true) == .pause)
        #expect(BackgroundMusicPolicy.action(for: .modeSelection, isEnabled: true) == .stop)
        #expect(BackgroundMusicPolicy.action(for: .winner(.playerOne), isEnabled: true) == .stop)
        #expect(BackgroundMusicPolicy.action(for: .loading, isEnabled: true) == .stop)
    }

    @Test func switchedOffMusicNeverPlays() {
        #expect(BackgroundMusicPolicy.action(for: .playing, isEnabled: false) == .stop)
    }

    // MARK: - The track

    @Test func theLoopIsEightBarsLong() {
        #expect(BackgroundMusicTrack.totalBeats == 32)
        #expect(abs(BackgroundMusicTrack.duration - 32 * 60 / 104) < 0.0001)
    }

    @Test func everyNoteStartsInsideTheLoop() {
        let notes = BackgroundMusicTrack.notes
        #expect(!notes.isEmpty)
        #expect(notes.allSatisfy { $0.start >= 0 && $0.start < BackgroundMusicTrack.totalBeats && $0.beats > 0 })
    }

    @Test func everyBeatHasADrumAndEveryBarHasBass() {
        let notes = BackgroundMusicTrack.notes
        let kicks = notes.filter { $0.voice == .kick }.count
        let snares = notes.filter { $0.voice == .snare }.count
        #expect(kicks + snares == Int(BackgroundMusicTrack.totalBeats))
        for bar in 0 ..< BackgroundMusicTrack.bars {
            let start = Double(bar * BackgroundMusicTrack.beatsPerBar)
            #expect(notes.contains { $0.voice == .bass && $0.start >= start && $0.start < start + 4 })
        }
    }

    // MARK: - The sound

    /// A low sample rate keeps the render quick; the music is the same.
    private static let testRate: Double = 8_000

    @Test func theLoopIsAudibleButNeverClips() {
        let samples = BackgroundMusicRenderer.render(sampleRate: Self.testRate)
        #expect(samples.count == Int((BackgroundMusicTrack.duration * Self.testRate).rounded()))
        let peak = samples.map(abs).max() ?? 0
        #expect(peak > 0.1)
        #expect(peak < 1)
    }

    @Test func theLoopSoundsTheSameEveryTime() {
        let first = BackgroundMusicRenderer.render(sampleRate: Self.testRate)
        let second = BackgroundMusicRenderer.render(sampleRate: Self.testRate)
        #expect(first == second)
    }

    @Test func theLoopJoinsWithoutAJump() {
        let samples = BackgroundMusicRenderer.render(sampleRate: Self.testRate)
        let largestStep = zip(samples, samples.dropFirst()).map { abs($1 - $0) }.max() ?? 0
        let seam = abs((samples.first ?? 0) - (samples.last ?? 0))
        // The seam is no rougher than the music itself.
        #expect(seam <= largestStep)
    }

    @Test func theLoopFitsInAnAudioBuffer() throws {
        let samples = BackgroundMusicRenderer.render(sampleRate: Self.testRate)
        let buffer = try #require(BackgroundMusicRenderer.makeBuffer(from: samples, sampleRate: Self.testRate))
        #expect(Int(buffer.frameLength) == samples.count)
    }

    // MARK: - Settings

    @Test func musicSettingsAreSavedAndOfferedToControllers() throws {
        let decoded = try JSONDecoder().decode(GamePreferences.self, from: Data("{}".utf8))
        #expect(decoded.musicEnabled)

        let (state, _) = TestStates.state()
        state.isMusicEnabled = true
        #expect(OptionsGamepadControl.items(for: state).suffix(2) == [.music, .musicVolume])
        state.musicVolume = 0.5
        OptionsGamepadControl.adjust(.musicVolume, by: 1, in: state)
        #expect(abs(state.musicVolume - 0.6) < 0.0001)
        OptionsGamepadControl.activate(.music, in: state)
        #expect(!state.isMusicEnabled)
        #expect(OptionsGamepadControl.items(for: state).last == .music)
    }
}
