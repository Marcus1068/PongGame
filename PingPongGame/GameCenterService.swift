// GameCenterService.swift
//
// Signs the player in to Game Center and mirrors the saved progress there:
// unlocked achievements and the records on the two leaderboards. Without a
// signed-in player everything stays local and nothing changes in the game.

import GameKit
#if os(macOS)
import AppKit
#else
import UIKit
#endif

/// The connection to Game Center.
@MainActor
@Observable
final class GameCenterService: PlayerProgressReporting {
    #if os(macOS)
    typealias PlatformViewController = NSViewController
    #else
    typealias PlatformViewController = UIViewController
    #endif

    /// Whether a player is signed in, so the game can offer the dashboard.
    private(set) var isAuthenticated = false

    /// The progress to send once the player is signed in.
    @ObservationIgnored private var latestProgress: PlayerProgress?
    /// Achievements already sent in this session.
    @ObservationIgnored private var reportedAchievements: Set<AchievementID> = []
    /// Leaderboard values already sent in this session.
    @ObservationIgnored private var submittedScores: [String: Int] = [:]
    @ObservationIgnored private var hasStartedSignIn = false

    /// Starts the sign-in. Game Center shows its own sign-in screen when the
    /// player isn't signed in yet, and then sends `progress`.
    func signIn(sending progress: PlayerProgress) {
        latestProgress = progress
        guard !hasStartedSignIn else { return }
        hasStartedSignIn = true
        // GameKit may call this several times and from any thread.
        GKLocalPlayer.local.authenticateHandler = { @Sendable [weak self] viewController, error in
            Task { @MainActor in
                self?.handleSignIn(viewController: viewController, failed: error != nil)
            }
        }
    }

    /// Opens the Game Center dashboard with the achievements and leaderboards.
    func showDashboard() {
        guard isAuthenticated else { return }
        GKAccessPoint.shared.trigger(state: .dashboard) { }
    }

    func report(_ progress: PlayerProgress) {
        latestProgress = progress
        guard isAuthenticated else { return }
        send(progress)
    }

    private func handleSignIn(viewController: PlatformViewController?, failed: Bool) {
        if let viewController {
            present(viewController)
            return
        }
        isAuthenticated = !failed && GKLocalPlayer.local.isAuthenticated
        if isAuthenticated, let latestProgress {
            send(latestProgress)
        }
    }

    /// Sends what Game Center doesn't have yet. A failed request is sent
    /// again with the next saved progress.
    private func send(_ progress: PlayerProgress) {
        let newAchievements = progress.achievements.subtracting(reportedAchievements)
        if !newAchievements.isEmpty {
            reportedAchievements.formUnion(newAchievements)
            let identifiers = newAchievements.map(GameCenterIDs.achievement)
            Task {
                do {
                    try await GKAchievement.report(Self.completedAchievements(identifiers))
                } catch {
                    reportedAchievements.subtract(newAchievements)
                }
            }
        }

        for score in GameCenterIDs.scores(for: progress) where submittedScores[score.leaderboardID] != score.value {
            submittedScores[score.leaderboardID] = score.value
            Task {
                do {
                    try await GKLeaderboard.submitScore(
                        score.value,
                        context: 0,
                        player: GKLocalPlayer.local,
                        leaderboardIDs: [score.leaderboardID]
                    )
                } catch {
                    submittedScores[score.leaderboardID] = nil
                }
            }
        }
    }

    private static func completedAchievements(_ identifiers: [String]) -> [GKAchievement] {
        identifiers.map { identifier in
            let achievement = GKAchievement(identifier: identifier)
            achievement.percentComplete = 100
            achievement.showsCompletionBanner = true
            return achievement
        }
    }

    /// Shows Game Center's sign-in screen above the game.
    private func present(_ viewController: PlatformViewController) {
        #if os(macOS)
        let dialog = GKDialogController.shared()
        dialog.parentWindow = NSApp.keyWindow ?? NSApp.windows.first
        if let gameKitController = viewController as? (NSViewController & GKViewController) {
            _ = dialog.present(gameKitController)
        }
        #else
        let windows = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
        guard var top = (windows.first(where: \.isKeyWindow) ?? windows.first)?.rootViewController else { return }
        while let presented = top.presentedViewController {
            top = presented
        }
        top.present(viewController, animated: true)
        #endif
    }
}
