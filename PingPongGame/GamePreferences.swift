// GamePreferences.swift
//
// User-adjustable settings.

import Foundation

/// User-adjustable settings that control visuals, difficulty, sound, and optional mechanics.
struct GamePreferences: Codable, Hashable {
    var visualTheme: VisualTheme = .synthwave
    var courtBackground: CourtBackground = .standard
    var baseBallSpeed: Double = 1.0
    var difficulty: Difficulty = .medium
    var aiStyle: AIStyle = .balanced
    var maxScore: Int = 5
    var matchDuration: MatchDuration = .scoreOnly
    var speedBoostEnabled: Bool = true
    /// Whether a match also needs a two-point lead to be won.
    var winByTwoEnabled: Bool = false
    /// Whether paddles may also move toward the net, not only up and down.
    var freeMovementEnabled: Bool = false
    var soundEnabled: Bool = true
    var soundVolume: Double = 0.8
    /// Whether the synthwave loop plays during matches.
    var musicEnabled: Bool = true
    var musicVolume: Double = 0.5
    var hapticsEnabled: Bool = true
    var enabledPowerUps: Set<PowerUpType> = Set(PowerUpType.allCases)

    init(
        visualTheme: VisualTheme = .synthwave,
        courtBackground: CourtBackground = .standard,
        baseBallSpeed: Double = 1.0,
        difficulty: Difficulty = .medium,
        aiStyle: AIStyle = .balanced,
        maxScore: Int = 5,
        matchDuration: MatchDuration = .scoreOnly,
        speedBoostEnabled: Bool = true,
        winByTwoEnabled: Bool = false,
        freeMovementEnabled: Bool = false,
        soundEnabled: Bool = true,
        soundVolume: Double = 0.8,
        musicEnabled: Bool = true,
        musicVolume: Double = 0.5,
        hapticsEnabled: Bool = true,
        enabledPowerUps: Set<PowerUpType> = Set(PowerUpType.allCases)
    ) {
        self.visualTheme = visualTheme
        self.courtBackground = courtBackground
        self.baseBallSpeed = baseBallSpeed
        self.difficulty = difficulty
        self.aiStyle = aiStyle
        self.maxScore = maxScore
        self.matchDuration = matchDuration
        self.speedBoostEnabled = speedBoostEnabled
        self.winByTwoEnabled = winByTwoEnabled
        self.freeMovementEnabled = freeMovementEnabled
        self.soundEnabled = soundEnabled
        self.soundVolume = soundVolume
        self.musicEnabled = musicEnabled
        self.musicVolume = musicVolume
        self.hapticsEnabled = hapticsEnabled
        self.enabledPowerUps = enabledPowerUps
    }

    private enum CodingKeys: String, CodingKey {
        case visualTheme
        case courtBackground
        case isBlackAndWhite
        case baseBallSpeed
        case difficulty
        case aiStyle
        case maxScore
        case matchDuration
        case speedBoostEnabled
        case winByTwoEnabled
        case freeMovementEnabled
        case soundEnabled
        case soundVolume
        case musicEnabled
        case musicVolume
        case hapticsEnabled
        case enabledPowerUps
    }

    /// Decodes the current preferences schema while migrating the old mono-mode flag to `visualTheme`.
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        // Older saves stored a simple boolean instead of the richer theme enum, so
        // preserve that intent when `visualTheme` is missing during migration.
        let legacyMonoMode = try container.decodeIfPresent(Bool.self, forKey: .isBlackAndWhite) ?? false

        visualTheme = try container.decodeIfPresent(VisualTheme.self, forKey: .visualTheme)
            ?? (legacyMonoMode ? .minimalMono : .synthwave)
        // Saves from before the backdrop setting, or with an option this
        // version doesn't know, start with the standard backdrop.
        courtBackground = (try? container.decodeIfPresent(CourtBackground.self, forKey: .courtBackground)) ?? .standard
        baseBallSpeed = try container.decodeIfPresent(Double.self, forKey: .baseBallSpeed) ?? 1.0
        difficulty = try container.decodeIfPresent(Difficulty.self, forKey: .difficulty) ?? .medium
        aiStyle = try container.decodeIfPresent(AIStyle.self, forKey: .aiStyle) ?? .balanced
        maxScore = try container.decodeIfPresent(Int.self, forKey: .maxScore) ?? 5
        matchDuration = try container.decodeIfPresent(MatchDuration.self, forKey: .matchDuration) ?? .scoreOnly
        speedBoostEnabled = try container.decodeIfPresent(Bool.self, forKey: .speedBoostEnabled) ?? true
        winByTwoEnabled = try container.decodeIfPresent(Bool.self, forKey: .winByTwoEnabled) ?? false
        freeMovementEnabled = try container.decodeIfPresent(Bool.self, forKey: .freeMovementEnabled) ?? false
        soundEnabled = try container.decodeIfPresent(Bool.self, forKey: .soundEnabled) ?? true
        soundVolume = try container.decodeIfPresent(Double.self, forKey: .soundVolume) ?? 0.8
        musicEnabled = try container.decodeIfPresent(Bool.self, forKey: .musicEnabled) ?? true
        musicVolume = try container.decodeIfPresent(Double.self, forKey: .musicVolume) ?? 0.5
        hapticsEnabled = try container.decodeIfPresent(Bool.self, forKey: .hapticsEnabled) ?? true
        enabledPowerUps = try container.decodeIfPresent(Set<PowerUpType>.self, forKey: .enabledPowerUps)
            ?? Set(PowerUpType.allCases)
    }

    /// Encodes only the current schema; the legacy `isBlackAndWhite` field is intentionally omitted.
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(visualTheme, forKey: .visualTheme)
        try container.encode(courtBackground, forKey: .courtBackground)
        try container.encode(baseBallSpeed, forKey: .baseBallSpeed)
        try container.encode(difficulty, forKey: .difficulty)
        try container.encode(aiStyle, forKey: .aiStyle)
        try container.encode(maxScore, forKey: .maxScore)
        try container.encode(matchDuration, forKey: .matchDuration)
        try container.encode(speedBoostEnabled, forKey: .speedBoostEnabled)
        try container.encode(winByTwoEnabled, forKey: .winByTwoEnabled)
        try container.encode(freeMovementEnabled, forKey: .freeMovementEnabled)
        try container.encode(soundEnabled, forKey: .soundEnabled)
        try container.encode(soundVolume, forKey: .soundVolume)
        try container.encode(musicEnabled, forKey: .musicEnabled)
        try container.encode(musicVolume, forKey: .musicVolume)
        try container.encode(hapticsEnabled, forKey: .hapticsEnabled)
        try container.encode(enabledPowerUps, forKey: .enabledPowerUps)
    }
}
