// GameState+Persistence.swift
//
// Saves preferences and progress locally and, when enabled, to iCloud key-value storage.

import Foundation

extension GameState {
    /// Persists user-adjustable settings, debouncing rapid slider updates into a single write.
    func persistPreferences() {
        guard !isApplyingCloudChange else { return }
        // Slider-backed properties (ballSpeed, soundVolume) can fire this on every
        // drag tick. Debounce so we only hit disk/iCloud once the value settles,
        // instead of encoding + writing on every intermediate frame.
        let preferences = GamePreferences(
            visualTheme: visualTheme,
            courtBackground: courtBackground,
            baseBallSpeed: ballSpeed,
            difficulty: difficulty,
            aiStyle: aiStyle,
            maxScore: maxScore,
            matchDuration: matchDuration,
            speedBoostEnabled: isSpeedBoostEnabled,
            winByTwoEnabled: isWinByTwoEnabled,
            freeMovementEnabled: isFreeMovementEnabled,
            soundEnabled: isSoundEnabled,
            soundVolume: soundVolume,
            musicEnabled: isMusicEnabled,
            musicVolume: musicVolume,
            hapticsEnabled: isHapticsEnabled,
            enabledPowerUps: enabledPowerUps
        )
        let scoreToPersist = maxScore

        preferencesSaveTask?.cancel()
        preferencesSaveTask = Task { [preferencesKey, defaults, syncsToCloud] in
            try? await Task.sleep(for: .milliseconds(300))
            guard !Task.isCancelled else { return }
            Self.save(preferences, key: preferencesKey, defaults: defaults, syncsToCloud: syncsToCloud)
            defaults.set(scoreToPersist, forKey: "endScore")
        }
    }

    /// The progress as it is saved.
    var savedProgress: PlayerProgress {
        PlayerProgress(lifetimeStats: lifetimeStats, leaderboard: leaderboard, achievements: achievements)
    }

    /// Persists long-lived player progress such as stats, leaderboard entries, and achievements,
    /// and passes it on to Game Center.
    func persistProgress() {
        let progress = savedProgress
        Self.save(progress, key: progressKey, defaults: defaults, syncsToCloud: syncsToCloud)
        progressReporter?.report(progress)
    }

    /// Loads a Codable value from iCloud key-value storage, falling back to local defaults when needed.
    static func load<T: Decodable>(_ type: T.Type, key: String, defaults: UserDefaults, syncsToCloud: Bool) -> T? {
        // Prefer the cloud copy when one exists so settings/progress can roam
        // across devices, while still working offline from local storage.
        let cloudData = syncsToCloud ? NSUbiquitousKeyValueStore.default.data(forKey: key) : nil
        guard let data = cloudData ?? defaults.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(type, from: data)
    }

    /// Encodes and writes a Codable value to local defaults and, when enabled, iCloud key-value storage.
    static func save<T: Encodable>(_ value: T, key: String, defaults: UserDefaults, syncsToCloud: Bool) {
        guard let data = try? JSONEncoder().encode(value) else { return }
        defaults.set(data, forKey: key)
        // NSUbiquitousKeyValueStore syncs to iCloud on its own schedule. Calling
        // `synchronize()` here is redundant (Apple's docs call it unnecessary) and
        // forces an expensive synchronous flush on the calling thread/actor.
        if syncsToCloud {
            NSUbiquitousKeyValueStore.default.set(data, forKey: key)
        }
    }
}
