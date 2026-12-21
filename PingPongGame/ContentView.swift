// ContentView.swift
//
// Root SwiftUI container for PingPong Retro.
// It owns the single shared `GameState`, swaps between the loading screen and
// live game, and coordinates overlays plus modal sheets for secondary screens.

import SwiftUI

/// Root view that wires the shared game state into the main game scene and supporting UI.
struct ContentView: View {
    @State private var gameState = GameState()
    @State private var activeSheet: ActiveSheet?
    @State private var resumeAfterSheet = false
    @State private var gamepad = GamepadMenuInput()
    #if os(macOS)
    /// The game window's size, which the sheets size themselves by.
    @State private var windowSize = CGSize(width: 1200, height: 800)
    #endif
    @State private var controllerMonitor = ControllerConnectionMonitor()
    @State private var gameCenter = GameCenterService()
    @State private var onboardingTips = OnboardingTips()
    @State private var music = BackgroundMusicPlayer()
    /// Set when the stats close to open the Game Center dashboard.
    @State private var showsGameCenterAfterSheet = false
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Builds the top-level loading flow, game scene, overlays, and modal sheets.
    var body: some View {
        ZStack {
            if gameState.gamePhase == .loading {
                LoadingScreenView(soundEnabled: gameState.isSoundEnabled, soundVolume: gameState.soundVolume) {
                    withAnimation(.easeInOut(duration: 0.4)) {
                        gameState.completeLoading()
                    }
                }
                .transition(.opacity)
            } else {
                PongGameView(
                    gameState: gameState,
                    onShowAbout: { present(sheet: .about) },
                    onShowOptions: { present(sheet: .options) },
                    onShowStats: { present(sheet: .stats) }
                )
                .transition(.opacity)
            }
        }
        // Tell the player which controller was recognized. An open sheet
        // covers the message, which then shows only behind it.
        .overlay(alignment: .top) {
            if let notice = controllerMonitor.notice {
                ControllerConnectedToast(notice: notice)
                    .padding(.top, Self.toastTopPadding)
                    // With Reduce Motion the message fades in instead of sliding.
                    .transition(reduceMotion ? .opacity : .move(edge: .top).combined(with: .opacity))
                    .allowsHitTesting(false)
                    .task(id: notice.id) {
                        AccessibilityNotification.Announcement(
                            String(localized: .controllerConnected(notice.name))
                        ).post()
                        try? await Task.sleep(for: ControllerConnectionMonitor.noticeDuration)
                        controllerMonitor.dismiss(notice)
                    }
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: controllerMonitor.notice)
        .task { await controllerMonitor.run() }
        .task {
            gameState.progressReporter = gameCenter
            gameState.onboardingReporter = onboardingTips
            gameCenter.signIn(sending: gameState.savedProgress)
        }
        .onChange(of: gameState.isFreeMovementEnabled, initial: true, updateTipRules)
        .onChange(of: gameState.enabledPowerUps.isEmpty, initial: true, updateTipRules)
        .onChange(of: gameState.gamePhase, initial: true, updateMusic)
        .onChange(of: gameState.isMusicEnabled, updateMusic)
        .onChange(of: gameState.musicVolume, updateMusic)
        .publishesScreenReservations()
        // A sheet in front takes the controller; the screens behind it wait.
        .environment(\.gamepadEventsEnabled, activeSheet == nil)
        #if os(tvOS)
        // A TV sheet is a small card in the middle of the screen; the
        // secondary screens need the whole screen to be readable from the couch.
        .fullScreenCover(item: $activeSheet, onDismiss: sheetDidDismiss) { sheet in
            ActiveSheetContent(
                sheet: sheet,
                gameState: gameState,
                onDismiss: dismissSheet,
                onShowGameCenter: gameCenterAction
            )
                .environment(gamepad)
                .environment(\.gamepadEventsEnabled, true)
        }
        #else
        .sheet(item: $activeSheet, onDismiss: sheetDidDismiss) { sheet in
            ActiveSheetContent(
                sheet: sheet,
                gameState: gameState,
                onDismiss: dismissSheet,
                onShowGameCenter: gameCenterAction
            )
                .environment(gamepad)
                .environment(\.gamepadEventsEnabled, true)
                #if os(macOS)
                // Wide and tall in the window, so the two columns fit and
                // the sheet fills a full-screen window instead of a strip.
                .frame(
                    width: SheetLayout.macSheetSize(in: windowSize).width,
                    height: SheetLayout.macSheetSize(in: windowSize).height
                )
                #endif
        }
        #endif
        #if os(macOS)
        .onGeometryChange(for: CGSize.self) { $0.size } action: { windowSize = $0 }
        #endif
        .environment(gamepad)
        #if !os(tvOS)
        // The Mac, iPhone and iPad have no system navigation of app screens
        // with a controller, so the app reads the controller itself. Apple TV
        // moves its focus with controllers on its own.
        .task { await gamepad.run() }
        #endif
        // Pause a live rally when the player leaves, so they don't come back to
        // points scored while they were away. The match stays paused on return.
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase != .active {
                gameState.pauseGame()
            }
        }
        #if os(macOS)
        // A Mac window can stay in the active scene phase while another app has
        // focus, so also pause when this app stops being the frontmost one.
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didResignActiveNotification)) { _ in
            gameState.pauseGame()
        }
        #endif
        #if os(iOS)
        // Fullscreen: hide the status bar and auto-hide the home indicator.
        .statusBarHidden()
        .persistentSystemOverlays(.hidden)
        #endif
        #if os(macOS)
        .frame(minWidth: 900, minHeight: 640)
        #endif
    }

    #if os(macOS)
    /// Below the Mac toolbar, so the message doesn't cover its buttons.
    private static let toastTopPadding: CGFloat = 84
    #else
    private static let toastTopPadding: CGFloat = 40
    #endif

    /// Presents a sheet and pauses live gameplay so background simulation does not continue off-screen.
    private func present(sheet: ActiveSheet) {
        // Remember whether the sheet interrupted active play so dismissal only
        // resumes matches that were actually running before presentation.
        resumeAfterSheet = gameState.gamePhase == .playing
        if resumeAfterSheet {
            gameState.pauseGame()
        }
        activeSheet = sheet
    }

    /// Offered in the stats while a player is signed in to Game Center.
    private var gameCenterAction: (() -> Void)? {
        guard gameCenter.isAuthenticated else { return nil }
        return { showGameCenter() }
    }

    /// Closes the stats and opens the Game Center dashboard once they are gone.
    /// The match stays paused, since the dashboard covers the court.
    private func showGameCenter() {
        showsGameCenterAfterSheet = true
        resumeAfterSheet = false
        dismissSheet()
    }

    /// Runs after a sheet has left the screen.
    private func sheetDidDismiss() {
        dismissSheet()
        if showsGameCenterAfterSheet {
            showsGameCenterAfterSheet = false
            gameCenter.showDashboard()
        }
    }

    /// Lets the start screen's tips know which features are switched on.
    private func updateTipRules() {
        OnboardingTips.update(
            isFreeMovementOn: gameState.isFreeMovementEnabled,
            arePowerUpsOn: !gameState.enabledPowerUps.isEmpty
        )
    }

    /// Plays, pauses or stops the background loop to match the game.
    private func updateMusic() {
        let action = BackgroundMusicPolicy.action(for: gameState.gamePhase, isEnabled: gameState.isMusicEnabled)
        music.apply(action, volume: gameState.musicVolume)
    }

    /// Dismisses the active sheet and resumes the match if it was paused for presentation.
    private func dismissSheet() {
        activeSheet = nil
        if resumeAfterSheet {
            resumeAfterSheet = false
            gameState.resumeGame()
        }
    }
}

#Preview {
    ContentView()
}
