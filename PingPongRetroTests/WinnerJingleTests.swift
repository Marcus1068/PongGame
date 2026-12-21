// WinnerJingleTests.swift
//
// Which jingle plays for each way a match ends, and that every jingle
// renders as a clean, audible clip.

import AVFAudio
import Testing
@testable import PingPongRetro

@MainActor
struct WinnerJingleTests {
    @Test func beatingTheComputerPlaysTheVictory() {
        #expect(WinnerJingle.jingle(for: .playerOne, mode: .onePlayer, endlessRun: nil) == .victory)
    }

    @Test func losingToTheComputerPlaysTheDefeat() {
        #expect(WinnerJingle.jingle(for: .playerTwo, mode: .onePlayer, endlessRun: nil) == .defeat)
    }

    @Test(arguments: [WinnerSide.playerOne, .playerTwo])
    func eitherWinnerOfATwoPlayerMatchGetsTheVictory(winner: WinnerSide) {
        #expect(WinnerJingle.jingle(for: winner, mode: .twoPlayers, endlessRun: nil) == .victory)
    }

    @Test func endlessRecordGetsItsOwnJingle() {
        let run = EndlessRunResult(returns: 12, previousBest: 8)
        #expect(WinnerJingle.jingle(for: .playerTwo, mode: .endless, endlessRun: run) == .endlessRecord)
    }

    @Test func endlessRunBelowTheRecordGetsTheQuietDefeat() {
        let run = EndlessRunResult(returns: 5, previousBest: 8)
        let jingle = WinnerJingle.jingle(for: .playerTwo, mode: .endless, endlessRun: run)
        #expect(jingle == .endlessRunOver)
        #expect(jingle.notes == WinnerJingle.defeat.notes)
        #expect(jingle.volume < WinnerJingle.defeat.volume)
    }

    @Test func onlyHappyEndingsHaveACrowd() {
        #expect(WinnerJingle.victory.hasCrowd)
        #expect(WinnerJingle.endlessRecord.hasCrowd)
        #expect(!WinnerJingle.defeat.hasCrowd)
        #expect(!WinnerJingle.endlessRunOver.hasCrowd)
    }

    @Test func victoryAndRecordSoundDifferent() {
        #expect(WinnerJingle.victory.notes != WinnerJingle.endlessRecord.notes)
    }

    @Test func midiNumbersMapToConcertPitch() {
        #expect(JingleNote.frequency(midi: 69) == 440)
        #expect(abs(JingleNote.frequency(midi: 60) - 261.63) < 0.01)
        #expect(abs(JingleNote.frequency(midi: 81) - 880) < 0.001)
    }

    @Test(arguments: [WinnerJingle.victory, .defeat, .endlessRecord, .endlessRunOver])
    func everyJingleRendersACleanClip(jingle: WinnerJingle) throws {
        let clip = try #require(JingleRenderer.makeBuffer(for: jingle, volume: 1))
        let data = try #require(clip.buffer.floatChannelData?[0])
        let samples = UnsafeBufferPointer(start: data, count: Int(clip.buffer.frameLength))
        let peak = samples.map(abs).max() ?? 0

        // Within half a sample of the planned length.
        let length = Double(samples.count) / JingleRenderer.sampleRate
        #expect(abs(length - JingleRenderer.duration(of: jingle)) <= 0.5 / JingleRenderer.sampleRate)
        #expect(peak > 0.03, "The clip should be audible")
        #expect(peak <= 1, "The clip must not clip")
        // Starts and ends silently, so nothing clicks.
        #expect(abs(samples.first ?? 1) < 0.01)
        #expect(abs(samples.last ?? 1) < 0.01)
    }

    @Test func clipLastsUntilItsLastNote() {
        let lastNote = WinnerJingle.defeat.notes.map(\.end).max() ?? 0
        #expect(JingleRenderer.duration(of: .defeat) > lastNote)
        #expect(JingleRenderer.duration(of: .victory) >= JingleRenderer.crowdDuration)
    }

    @Test func volumeScalesTheClip() throws {
        let loud = try #require(JingleRenderer.makeBuffer(for: .defeat, volume: 1))
        let quiet = try #require(JingleRenderer.makeBuffer(for: .defeat, volume: 0.5))
        let loudSamples = try #require(loud.buffer.floatChannelData?[0])
        let quietSamples = try #require(quiet.buffer.floatChannelData?[0])
        // The defeat has no crowd noise, so both clips hold the same tune.
        let index = Int(0.2 * JingleRenderer.sampleRate)
        #expect(loudSamples[index] != 0)
        #expect(abs(quietSamples[index] - loudSamples[index] / 2) < 0.0001)
    }
}
