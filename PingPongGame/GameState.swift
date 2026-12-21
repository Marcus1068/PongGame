// GameState.swift
//
// Main observable state container for PingPong Retro.
// This file centralizes match flow, player-facing settings, saved progress, and
// persistence to local storage plus iCloud key-value sync.

import Foundation
import Observation

/// Single source of truth for gameplay state, preferences, match stats, and persisted progress.
@MainActor
@Observable
final class GameState {
    var playerScore: Int = 0
    var opponentScore: Int = 0
    var gameMode: GameMode = .onePlayer
    var gamePhase: GamePhase = .loading
    var winningSide: WinnerSide?

    var visualTheme: VisualTheme {
        didSet { persistPreferences() }
    }

    /// The backdrop the scene draws behind the court.
    var courtBackground: CourtBackground {
        didSet { persistPreferences() }
    }

    var ballSpeed: Double {
        didSet { persistPreferences() }
    }

    var difficulty: Difficulty {
        didSet { persistPreferences() }
    }

    var aiStyle: AIStyle {
        didSet { persistPreferences() }
    }

    var maxScore: Int {
        didSet { persistPreferences() }
    }

    var matchDuration: MatchDuration {
        didSet {
            persistPreferences()
            if !hasStarted {
                remainingMatchTime = matchDuration.seconds
            }
        }
    }

    var isSpeedBoostEnabled: Bool {
        didSet { persistPreferences() }
    }

    /// Whether paddles may also move toward the net, up to a safe distance
    /// from the center line.
    var isFreeMovementEnabled: Bool {
        didSet { persistPreferences() }
    }

    var isSoundEnabled: Bool {
        didSet { persistPreferences() }
    }

    var soundVolume: Double {
        didSet { persistPreferences() }
    }

    var isHapticsEnabled: Bool {
        didSet { persistPreferences() }
    }

    var enabledPowerUps: Set<PowerUpType> {
        didSet { persistPreferences() }
    }

    var currentMatchStats = MatchStatistics()
    var lifetimeStats: LifetimeStatistics
    var leaderboard: [LeaderboardEntry]
    var achievements: Set<AchievementID>
    var remainingMatchTime: TimeInterval?
    var canReplayLastPoint = false
    var activePowerUp: PowerUpType?
    var powerUpStatusText: String?
    /// Footer message about the latest match event. Set it through
    /// `showHighlight(_:duration:)` and `clearHighlight()` so its timer stays in step.
    private(set) var latestHighlightText: String?

    /// Live play time left before `latestHighlightText` clears itself, or `nil`
    /// when the current message stays until something replaces it.
    @ObservationIgnored private var highlightTimeRemaining: TimeInterval?

    /// The latest message for VoiceOver, spoken by the game view. Set it
    /// through `announce(_:)` and the other helpers in GameState+Announcements.swift.
    var announcement: GameAnnouncement?

    /// The outcome of the Endless run that just ended, for the result screen.
    var lastEndlessRun: EndlessRunResult?

    /// Receives saved progress, such as Game Center, which mirrors
    /// achievements and records. Set by the app; tests leave it empty.
    @ObservationIgnored var progressReporter: (any PlayerProgressReporting)?
    /// Learns what the player has discovered, for the onboarding tips.
    @ObservationIgnored var onboardingReporter: (any OnboardingEventReporting)?

    // Storage state, internal so the persistence and iCloud extensions in
    // GameState+Persistence.swift and GameState+CloudSync.swift can reach it.
    // Nothing outside GameState should touch these.
    @ObservationIgnored let preferencesKey = "PingPongRetro.preferences"
    @ObservationIgnored let progressKey = "PingPongRetro.progress"
    @ObservationIgnored let defaults: UserDefaults
    @ObservationIgnored let syncsToCloud: Bool
    @ObservationIgnored var preferencesSaveTask: Task<Void, Never>?
    /// Set while values from iCloud are applied, so they are not written straight back.
    @ObservationIgnored var isApplyingCloudChange = false
    @ObservationIgnored var cloudChangeObserver: (any NSObjectProtocol)?

    /// Loads saved preferences and progress, then seeds the initial menu state.
    /// - Parameters:
    ///   - defaults: Local store for preferences and progress; tests inject an isolated suite.
    ///   - syncsToCloud: Whether to also read/write the iCloud key-value store.
    init(defaults: UserDefaults = .standard, syncsToCloud: Bool = true) {
        self.defaults = defaults
        self.syncsToCloud = syncsToCloud
        // Prefer the current Codable preferences payload when available, but keep
        // supporting the older standalone `endScore` value as a migration fallback.
        let preferences = Self.load(
            GamePreferences.self,
            key: "PingPongRetro.preferences",
            defaults: defaults,
            syncsToCloud: syncsToCloud
        ) ?? GamePreferences(maxScore: defaults.object(forKey: "endScore") as? Int ?? 5)
        let progress = Self.load(
            PlayerProgress.self,
            key: "PingPongRetro.progress",
            defaults: defaults,
            syncsToCloud: syncsToCloud
        ) ?? PlayerProgress()

        visualTheme = preferences.visualTheme
        courtBackground = preferences.courtBackground
        ballSpeed = preferences.baseBallSpeed
        difficulty = preferences.difficulty
        aiStyle = preferences.aiStyle
        maxScore = preferences.maxScore
        matchDuration = preferences.matchDuration
        isSpeedBoostEnabled = preferences.speedBoostEnabled
        isFreeMovementEnabled = preferences.freeMovementEnabled
        isSoundEnabled = preferences.soundEnabled
        soundVolume = preferences.soundVolume
        isHapticsEnabled = preferences.hapticsEnabled
        enabledPowerUps = preferences.enabledPowerUps
        lifetimeStats = progress.lifetimeStats
        leaderboard = progress.leaderboard
        achievements = progress.achievements
        remainingMatchTime = preferences.matchDuration.seconds

        if syncsToCloud {
            observeCloudChanges()
        }
    }

    isolated deinit {
        if let cloudChangeObserver {
            NotificationCenter.default.removeObserver(cloudChangeObserver)
        }
    }

    /// Advances from the loading screen to the mode-selection menu.
    func completeLoading() {
        gamePhase = .modeSelection
    }

    /// Resets per-match state and starts a fresh game in the selected mode.
    func startMatch(mode: GameMode) {
        gameMode = mode
        playerScore = 0
        opponentScore = 0
        winningSide = nil
        activePowerUp = nil
        powerUpStatusText = nil
        clearHighlight()
        canReplayLastPoint = false
        lastEndlessRun = nil
        currentMatchStats = MatchStatistics(matchStartDate: .now)
        // An Endless run lasts until the player misses, without a clock.
        remainingMatchTime = mode == .endless ? nil : matchDuration.seconds
        gamePhase = .playing
    }

    /// Clears transient match state and returns to the mode-selection menu.
    func resetToMenu() {
        playerScore = 0
        opponentScore = 0
        winningSide = nil
        activePowerUp = nil
        powerUpStatusText = nil
        clearHighlight()
        canReplayLastPoint = false
        remainingMatchTime = matchDuration.seconds
        gamePhase = .modeSelection
    }

    /// Pauses an in-progress match without affecting other phases.
    func pauseGame() {
        guard case .playing = gamePhase else { return }
        gamePhase = .paused
    }

    /// Resumes a match that was previously paused.
    func resumeGame() {
        guard case .paused = gamePhase else { return }
        gamePhase = .playing
    }

    /// Toggles between playing and paused when a live match is active.
    func togglePause() {
        switch gamePhase {
        case .playing:
            gamePhase = .paused
        case .paused:
            gamePhase = .playing
        default:
            break
        }
    }

    /// Enters replay mode for the most recent point and records the replay view in stats.
    func beginReplay() {
        guard canReplayLastPoint else { return }
        gamePhase = .replaying
        currentMatchStats.replayCount += 1
        lifetimeStats.totalReplaysViewed += 1
        persistProgress()
    }

    /// Leaves replay mode, restoring either paused or active gameplay.
    func endReplay(returningToPaused paused: Bool) {
        gamePhase = paused ? .paused : .playing
    }

    /// Applies a scored point, including sudden-death overtime and normal win checks.
    func registerPoint(for side: WinnerSide) {
        // In Endless the only way to lose the ball is to miss it, which ends the run.
        if gameMode == .endless {
            completeMatch(winner: side)
            return
        }

        switch side {
        case .playerOne:
            playerScore += 1
        case .playerTwo:
            opponentScore += 1
        }

        // Once overtime starts, the clock has already expired; the very next point
        // ends the match immediately instead of checking the normal score target.
        if currentMatchStats.reachedOvertime {
            completeMatch(winner: side)
            return
        }

        if playerScore >= maxScore {
            completeMatch(winner: .playerOne)
        } else if opponentScore >= maxScore {
            completeMatch(winner: .playerTwo)
        } else {
            announcePoint(for: side)
        }
    }

    func registerHit() {
        currentMatchStats.totalHits += 1
    }

    func registerRallyLength(_ rally: Int) {
        currentMatchStats.longestRally = max(currentMatchStats.longestRally, rally)
    }

    func registerSpeedBoost() {
        currentMatchStats.speedBoostsTriggered += 1
    }

    /// Records a collected power-up and updates stats/achievements from player one's perspective.
    func registerPowerUpCollected(_ powerUp: PowerUpType, collectedBy owner: WinnerSide) {
        showHighlight(String(localized: "Collected \(powerUp.title)"))
        // Only credit the tracked player's (playerOne's) stats/achievements. Lifetime
        // stats and achievements are always from playerOne's perspective (see
        // finalizeProgress), so a power-up grabbed by the AI/Player 2 must not count.
        guard owner == .playerOne else { return }
        onboardingReporter?.playerDidCollectPowerUp()
        currentMatchStats.powerUpsCollected += 1
        currentMatchStats.lastPowerUpsCollected.insert(powerUp)
        lifetimeStats.totalPowerUpsCollected += 1
        if currentMatchStats.lastPowerUpsCollected.count == PowerUpType.allCases.count {
            unlock(.collector)
        }
        persistProgress()
    }

    /// Adds live (unpaused) frame time to the current match's played duration.
    func registerPlayTime(_ deltaTime: TimeInterval) {
        guard case .playing = gamePhase else { return }
        currentMatchStats.matchDurationPlayed += deltaTime
    }

    /// Decrements the match clock and decides whether time expiration causes overtime or a winner.
    func updateRemainingMatchTime(elapsed deltaTime: TimeInterval) {
        guard let remainingMatchTime, case .playing = gamePhase else { return }
        if currentMatchStats.reachedOvertime { return }

        let updated = max(remainingMatchTime - deltaTime, 0)
        self.remainingMatchTime = updated

        guard updated == 0 else { return }

        // A tied timed match becomes sudden death; otherwise the leader wins as
        // soon as regulation time expires.
        if playerScore == opponentScore {
            currentMatchStats.reachedOvertime = true
            // Stays up for the rest of overtime, which ends with the next point.
            showHighlight(String(localized: "Overtime: next point wins"), duration: nil)
            announce(String(localized: "Overtime: next point wins"))
        } else if playerScore > opponentScore {
            completeMatch(winner: .playerOne)
        } else {
            completeMatch(winner: .playerTwo)
        }
    }

    /// Shows a footer message. A message with a duration clears itself after that
    /// much live play time; with `nil` it stays until replaced or cleared.
    func showHighlight(_ text: String, duration: TimeInterval? = GameConfig.highlightDuration) {
        latestHighlightText = text
        highlightTimeRemaining = duration
    }

    /// Removes the footer message and any countdown attached to it.
    func clearHighlight() {
        latestHighlightText = nil
        highlightTimeRemaining = nil
    }

    /// Counts down the current timed message by one frame of live play and
    /// clears it once its time is up. Paused and replay time do not count.
    func advanceHighlightTimer(by deltaTime: TimeInterval) {
        guard let highlightTimeRemaining else { return }
        let updated = highlightTimeRemaining - deltaTime
        if updated <= 0 {
            clearHighlight()
        } else {
            self.highlightTimeRemaining = updated
        }
    }
}
