// PauseOverlay.swift
//
// This view dims the gameplay scene and presents the paused-state UI. It is
// intentionally lightweight: both the background tap target and the Resume
// button funnel back into `GameState` so the scene can continue from the same
// point it was paused. End Match gives up the match and returns to the start
// screen without recording a result.
import SwiftUI

/// Full-screen pause layer shown when the match is temporarily suspended.
struct PauseOverlay: View {
    var gameState: GameState

    /// Gap between Resume and End Match. Apple TV enlarges the focused
    /// button, so it needs more room to keep the two apart.
    #if os(tvOS)
    private static let buttonSpacing: CGFloat = 40
    /// The focused pause button, so Resume is focused when the pause screen opens.
    @FocusState private var focusedButton: PauseMenuTarget?
    #else
    private static let buttonSpacing: CGFloat = 16
    #endif
    #if os(iOS)
    /// A landscape iPhone is short, so the pause screen tightens up there to
    /// stay clear of the toolbar.
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    #endif

    var body: some View {
        ZStack {
            #if os(tvOS)
            // Focus could land on a full-screen button, so on Apple TV the
            // backdrop only dims the court.
            Color.black.opacity(0.6)
                .ignoresSafeArea()
            #else
            // Make the whole dimmed backdrop a resume target so the player can
            // jump back into the rally with a single tap or click.
            Button {
                withAnimation(.easeIn(duration: 0.15)) {
                    gameState.resumeGame()
                }
            } label: {
                Color.black.opacity(0.6)
                    .ignoresSafeArea()
            }
            .buttonStyle(.plain)
            #endif

            VStack(spacing: isCompactHeight ? 14 : 24) {
                Image(systemName: "pause.circle.fill")
                    .font(.system(size: isCompactHeight ? 56 : 96))
                    .foregroundStyle(.white.opacity(0.9))
                    .accessibilityHidden(true)

                Text("Game Paused")
                    .font(.system(.largeTitle, design: .rounded, weight: .bold))
                    .foregroundStyle(.white)

                if let timer = gameState.formattedTimer {
                    Text(String(localized: "Clock: \(timer)"))
                        .font(.headline.monospacedDigit())
                        .foregroundStyle(.white.opacity(0.75))
                }

                VStack(spacing: Self.buttonSpacing) {
                    Button {
                        withAnimation(.easeIn(duration: 0.15)) {
                            gameState.resumeGame()
                        }
                    } label: {
                        Text("Resume")
                            .font(.title3.bold())
                            .foregroundStyle(.black)
                            .padding(.horizontal, 40)
                            .padding(.vertical, 14)
                            .background(
                                LinearGradient(colors: [.cyan, .purple], startPoint: .leading, endPoint: .trailing),
                                in: Capsule()
                            )
                    }
                    .buttonStyle(.plain)
                    .gamepadTarget(PauseMenuTarget.resume, ring: .capsule)
                    #if os(tvOS)
                    .focused($focusedButton, equals: .resume)
                    #endif

                    Button {
                        withAnimation {
                            gameState.resetToMenu()
                        }
                    } label: {
                        PauseEndMatchLabel()
                    }
                    .buttonStyle(.plain)
                    .gamepadTarget(PauseMenuTarget.endMatch, ring: .capsule)
                }
                #if os(tvOS)
                // Spans the screen so down from the toolbar in the corner
                // finds the buttons, though they sit nowhere below it.
                .frame(maxWidth: .infinity)
                .focusSection()
                #endif
            }
            // Stay on the net line, and out of the fold on a partially open device.
            .inPrimaryArea()
        }
        #if os(tvOS)
        // Right after a match starts, the court hasn't taken focus yet, and
        // tvOS would pick the toolbar's New Match button instead of the
        // default; setting the focus on appear always lands on Resume.
        .defaultFocus($focusedButton, .resume)
        .onAppear { focusedButton = .resume }
        #endif
        .transition(.opacity)
    }

    private var isCompactHeight: Bool {
        #if os(iOS)
        verticalSizeClass == .compact
        #else
        false
        #endif
    }
}
