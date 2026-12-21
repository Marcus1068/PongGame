// BackgroundMusicPlayer.swift
//
// Plays the synthesized background loop. The loop is rendered once, off the
// main actor, the first time it's needed. On iPhone and iPad the music stays
// silent while another app plays audio, as Apple asks of games.

import AVFoundation

/// Plays, pauses and stops the background loop.
final class BackgroundMusicPlayer {
    private let engine = AVAudioEngine()
    private let player = AVAudioPlayerNode()
    private var buffer: AVAudioPCMBuffer?
    private var renderTask: Task<Void, Never>?
    /// Whether the loop is queued on the player, so play can carry on.
    private var isScheduled = false
    /// The last action asked for, which a finished render picks up.
    private var wanted: BackgroundMusicPolicy.Action = .stop
    private var level: Float = 0

    /// Brings the music in line with the game. `volume` runs from 0 to 1.
    func apply(_ action: BackgroundMusicPolicy.Action, volume: Double) {
        wanted = action
        level = Float(min(max(volume, 0), 1)) * BackgroundMusicPolicy.maximumLevel
        player.volume = level

        switch action {
        case .play:
            guard let buffer else {
                renderIfNeeded()
                return
            }
            play(buffer)
        case .pause:
            player.pause()
        case .stop:
            player.stop()
            isScheduled = false
            engine.stop()
        }
    }

    private func play(_ buffer: AVAudioPCMBuffer) {
        #if os(iOS)
        // Someone is listening to their own music or a podcast.
        guard !AVAudioSession.sharedInstance().secondaryAudioShouldBeSilencedHint else { return }
        #endif
        if player.engine == nil {
            engine.attach(player)
            engine.connect(player, to: engine.mainMixerNode, format: buffer.format)
        }
        do {
            if !engine.isRunning {
                try engine.start()
            }
        } catch {
            return
        }
        if !isScheduled {
            player.scheduleBuffer(buffer, at: nil, options: .loops)
            isScheduled = true
        }
        player.volume = level
        player.play()
    }

    /// Renders the loop in the background, then plays it if still wanted.
    private func renderIfNeeded() {
        guard renderTask == nil else { return }
        renderTask = Task {
            let samples = await Task.detached(priority: .utility) {
                BackgroundMusicRenderer.render()
            }.value
            buffer = BackgroundMusicRenderer.makeBuffer(from: samples)
            if wanted == .play, let buffer {
                play(buffer)
            }
        }
    }
}
