// ContentView.swift
//
// Root SwiftUI container for PingPong Retro.
// It owns the single shared `GameState`, swaps between the loading screen and
// live game, and coordinates overlays plus modal sheets for secondary screens.

import SwiftUI

/// Identifies which secondary screen is currently being presented as a sheet.
private enum ActiveSheet: String, Identifiable {
    case about
    case options
    case stats

    var id: String { rawValue }
}

/// Root view that wires the shared game state into the main game scene and supporting UI.
struct ContentView: View {
    @State private var gameState = GameState()
    @State private var activeSheet: ActiveSheet?
    @State private var resumeAfterSheet = false
    @State private var gamepad = GamepadMenuInput()
    #if os(tvOS) || os(macOS)
    @State private var controllerMonitor = ControllerConnectionMonitor()
    #endif
    @Environment(\.scenePhase) private var scenePhase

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

                if gameState.gamePhase == .modeSelection {
                    // Keep the mode picker above the initialized game scene so the
                    // background visuals are already visible while choosing a match.
                    ModeSelectionOverlay(gameState: gameState, onShowOptions: { present(sheet: .options) })
                }
            }
        }
        #if os(tvOS) || os(macOS)
        // Tell the player which controller was recognized. An open sheet
        // covers the message, which then shows only behind it.
        .overlay(alignment: .top) {
            if let notice = controllerMonitor.notice {
                ControllerConnectedToast(notice: notice)
                    .padding(.top, Self.toastTopPadding)
                    .transition(.move(edge: .top).combined(with: .opacity))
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
        #endif
        .publishesScreenReservations()
        // A sheet in front takes the controller; the screens behind it wait.
        .environment(\.gamepadEventsEnabled, activeSheet == nil)
        .sheet(item: $activeSheet, onDismiss: dismissSheet) { sheet in
            Group {
                switch sheet {
                case .about:
                    AboutView(onDismiss: dismissSheet)
                case .options:
                    OptionsView(gameState: gameState, onDismiss: dismissSheet)
                case .stats:
                    StatsView(gameState: gameState, onDismiss: dismissSheet)
                }
            }
            .environment(gamepad)
            .environment(\.gamepadEventsEnabled, true)
        }
        .environment(gamepad)
        #if os(macOS)
        // The Mac has no system navigation of app screens with a controller,
        // so the app reads the controller itself. Apple TV moves its focus
        // with controllers on its own.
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
