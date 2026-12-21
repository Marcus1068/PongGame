// GameState+CloudSync.swift
//
// Applies settings and progress that iCloud delivers from the player's other devices.

import Foundation

extension GameState {
    /// Listens for settings and progress that iCloud delivers from the player's
    /// other devices while the app is running.
    func observeCloudChanges() {
        let store = NSUbiquitousKeyValueStore.default
        cloudChangeObserver = NotificationCenter.default.addObserver(
            forName: NSUbiquitousKeyValueStore.didChangeExternallyNotification,
            object: store,
            queue: .main
        ) { [weak self] notification in
            let changedKeys = notification.userInfo?[NSUbiquitousKeyValueStoreChangedKeysKey] as? [String] ?? []
            // Delivered on the main queue, which is where GameState lives.
            MainActor.assumeIsolated {
                self?.reloadFromCloud(changedKeys: changedKeys)
            }
        }
    }

    /// Reads the changed keys from iCloud and applies whatever decodes.
    private func reloadFromCloud(changedKeys: [String]) {
        let store = NSUbiquitousKeyValueStore.default
        let decoder = JSONDecoder()
        let preferences = changedKeys.contains(preferencesKey)
            ? store.data(forKey: preferencesKey).flatMap { try? decoder.decode(GamePreferences.self, from: $0) }
            : nil
        let progress = changedKeys.contains(progressKey)
            ? store.data(forKey: progressKey).flatMap { try? decoder.decode(PlayerProgress.self, from: $0) }
            : nil
        applyCloudChange(preferences: preferences, progress: progress)
    }

    /// Applies settings and progress that arrived from another device.
    /// Settings take the other device's values, since the newest change wins.
    /// Progress is merged, so matches played on either device are kept.
    func applyCloudChange(preferences: GamePreferences?, progress remoteProgress: PlayerProgress?) {
        if let preferences {
            isApplyingCloudChange = true
            visualTheme = preferences.visualTheme
            courtBackground = preferences.courtBackground
            ballSpeed = preferences.baseBallSpeed
            difficulty = preferences.difficulty
            aiStyle = preferences.aiStyle
            maxScore = preferences.maxScore
            matchDuration = preferences.matchDuration
            isSpeedBoostEnabled = preferences.speedBoostEnabled
            isFreeMovementEnabled = preferences.freeMovementEnabled
            isWinByTwoEnabled = preferences.winByTwoEnabled
            isSoundEnabled = preferences.soundEnabled
            soundVolume = preferences.soundVolume
            isMusicEnabled = preferences.musicEnabled
            musicVolume = preferences.musicVolume
            isHapticsEnabled = preferences.hapticsEnabled
            enabledPowerUps = preferences.enabledPowerUps
            isApplyingCloudChange = false
            // iCloud already has these values; only the local copy needs them.
            Self.save(preferences, key: preferencesKey, defaults: defaults, syncsToCloud: false)
        }

        if let remoteProgress {
            let localProgress = PlayerProgress(
                lifetimeStats: lifetimeStats,
                leaderboard: leaderboard,
                achievements: achievements
            )
            let merged = localProgress.merged(with: remoteProgress)
            lifetimeStats = merged.lifetimeStats
            leaderboard = merged.leaderboard
            achievements = merged.achievements
            // Send the merge back only when this device added something, so two
            // devices settle on the same progress instead of echoing forever.
            let addsToCloud = syncsToCloud && merged != remoteProgress
            Self.save(merged, key: progressKey, defaults: defaults, syncsToCloud: addsToCloud)
        }
    }
}
