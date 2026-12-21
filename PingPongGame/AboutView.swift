// AboutView.swift
//
// Informational sheet describing what PingPong Retro includes and how it is
// controlled. It also gives a quick overview of the app's technology stack and
// credits so the rest of the UI can stay focused on play.

import SwiftUI

/// Static about screen that explains the app's features, controls, technology,
/// and authorship in the same card-based style as the other sheets.
struct AboutView: View {
    let onDismiss: () -> Void

    @State private var scrollPosition = ScrollPosition()

    /// The TV is viewed from afar with larger type, so the page uses more of
    /// its width there, as the TV settings list does.
    #if os(tvOS)
    private static let featureIconWidth: CGFloat = 48
    #else
    private static let featureIconWidth: CGFloat = 24
    #endif

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    #if os(tvOS)
                    TVScreenTitle("About")
                    #endif
                    heroCard
                        .tvScrollStop()
                    SheetColumns {
                        highlightsCard
                            .tvScrollStop()
                    } trailing: {
                        controlsCard
                            .tvScrollStop()
                        technologyCard
                            .tvScrollStop()
                        AboutLinksSection()
                            .tvScrollStop()
                        creditsCard
                            .tvScrollStop()
                    }
                }
                .padding(20)
                .frame(maxWidth: SheetLayout.contentWidth, alignment: .leading)
                .frame(maxWidth: .infinity)
            }
            .scrollPosition($scrollPosition)
            .background(RetroSheetBackground())
            .navigationTitle("About")
            .toolbar {
                SheetDoneToolbarItem(onDismiss: onDismiss)
            }
            #if os(tvOS)
            // The bar's title would stay put while the page scrolls under it;
            // the page shows its own heading, and Back closes it.
            .toolbar(.hidden, for: .navigationBar)
            #endif
        }
        .preferredColorScheme(.dark)
        #if os(tvOS)
        .onExitCommand(perform: onDismiss)
        #endif
        // With a controller, up and down jump to the top and the end of the
        // page, and every button closes it.
        .onGamepadCommand { command in
            switch command {
            case .moveUp: withAnimation { scrollPosition.scrollTo(edge: .top) }
            case .moveDown: withAnimation { scrollPosition.scrollTo(edge: .bottom) }
            case .activate, .back, .menu: onDismiss()
            case .moveLeft, .moveRight: break
            }
        }
    }

    private var heroCard: some View {
        HStack(alignment: .center, spacing: 18) {
            Circle()
                .fill(
                    RadialGradient(
                        colors: [.white, .cyan.opacity(0.82)],
                        center: .topLeading,
                        startRadius: 5,
                        endRadius: 42
                    )
                )
                .frame(width: 74, height: 74)
                .shadow(color: .cyan.opacity(0.45), radius: 16)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 8) {
                Text("PingPong Retro")
                    .font(.system(.title, design: .rounded, weight: .bold))
                    .foregroundStyle(
                        LinearGradient(colors: [.cyan, .purple], startPoint: .leading, endPoint: .trailing)
                    )

                Text(.aboutTagline)
                    .font(.body)
                    .foregroundStyle(.retroBodyText)

                ChipFlowLayout {
                    InfoChip("SwiftUI", symbol: "swift")
                    InfoChip("SpriteKit", symbol: "sparkles")
                    // Platform names stay the same in every language.
                    InfoChip(verbatim: "macOS + iOS + tvOS", symbol: "laptopcomputer.and.iphone")
                }
            }
        }
        .padding(22)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RetroCardBackground(colors: [.cyan.opacity(0.34), .purple.opacity(0.28)]))
    }

    private var highlightsCard: some View {
        AboutInfoSection(title: "Highlights") {
            VStack(alignment: .leading, spacing: 12) {
                featureRow(
                    title: "Flexible matches",
                    detail: .aboutMatchesDetail,
                    symbol: "gamecontroller.fill"
                )
                featureRow(
                    title: "Distinct opponents",
                    detail: "Choose both AI difficulty and play style for more varied matches.",
                    symbol: "brain"
                )
                featureRow(
                    title: "Moment-to-moment variety",
                    detail: "Collect paddle boost, slow motion, and curve shot power-ups during rallies.",
                    symbol: "bolt.fill"
                )
                featureRow(
                    title: "Progression",
                    detail: "Track lifetime stats, unlock achievements, and build a local leaderboard history.",
                    symbol: "chart.bar.fill"
                )
                featureRow(
                    title: .aboutGameCenterTitle,
                    detail: .aboutGameCenterDetail,
                    symbol: "trophy.fill"
                )
                featureRow(
                    title: .aboutSoundTitle,
                    detail: .aboutSoundDetail,
                    symbol: "music.note"
                )
                featureRow(
                    title: .aboutSyncTitle,
                    detail: .aboutSyncDetail,
                    symbol: "icloud.fill"
                )
                featureRow(
                    title: .aboutLanguagesTitle,
                    detail: .aboutLanguagesDetail,
                    symbol: "globe"
                )
            }
        }
    }

    private var controlsCard: some View {
        AboutInfoSection(title: "Controls") {
            VStack(alignment: .leading, spacing: 10) {
                // The sheet mirrors the active platform so players see the
                // control scheme that actually applies on this device.
                #if os(macOS)
                controlRow(title: "Player 1", detail: "W / S or Arrow Keys")
                controlRow(title: "Player 2", detail: "I / K in two-player mode")
                controlRow(title: "Pause", detail: "Space")
                controlRow(title: .aboutControlFreeMovementTitle, detail: .aboutControlFreeMovementMac)
                controlRow(title: .aboutControlControllerTitle, detail: .aboutControlController)
                #elseif os(tvOS)
                controlRow(title: "Player 1", detail: .aboutControlMoveTV)
                controlRow(title: "Player 2", detail: .aboutControlSecondPlayerTV)
                controlRow(title: "Pause", detail: .aboutControlPauseTV)
                controlRow(title: .aboutControlMenusTitle, detail: .aboutControlMenusTV)
                controlRow(title: .aboutControlFreeMovementTitle, detail: .aboutControlFreeMovementTV)
                #else
                controlRow(title: "Player 1", detail: "Drag on the right side")
                controlRow(title: "Player 2", detail: "Drag on the left side in two-player mode")
                controlRow(title: "Pause", detail: "Use the HUD button")
                controlRow(title: .aboutControlFreeMovementTitle, detail: .aboutControlFreeMovementTouch)
                controlRow(title: .aboutControlControllerTitle, detail: .aboutControlController)
                #endif
                controlRow(title: .aboutControlSpinTitle, detail: .aboutControlSpin)
            }
        }
    }

    private var technologyCard: some View {
        AboutInfoSection(title: "Technology") {
            VStack(alignment: .leading, spacing: 10) {
                Text("Built with SwiftUI, SpriteKit, Observation, and AVFoundation.")
                Text(.aboutStorageNote)
                    .foregroundStyle(.secondary)
            }
            .font(.subheadline)
        }
    }

    private var creditsCard: some View {
        AboutInfoSection(title: "Credits") {
            VStack(alignment: .leading, spacing: 6) {
                Text("© 2026 Marcus Deuß")
                Text(.licenseNotice)
                    .foregroundStyle(.secondary)
                Text(.aboutVersion(AppVersion.marketing, AppVersion.build))
                    .foregroundStyle(.secondary)
            }
            .font(.subheadline)
        }
    }

    /// Small row helpers keep the section contents compact.
    private func featureRow(
        title: LocalizedStringResource,
        detail: LocalizedStringResource,
        symbol: String
    ) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: symbol)
                .frame(width: Self.featureIconWidth)
                .foregroundStyle(.cyan)
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                Text(detail)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func controlRow(title: LocalizedStringResource, detail: LocalizedStringResource) -> some View {
        HStack {
            Text(title)
            Spacer()
            Text(detail)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.trailing)
                // Long texts wrap instead of ending in an ellipsis in a narrow column.
                .fixedSize(horizontal: false, vertical: true)
        }
        .font(.subheadline)
    }
}

#Preview {
    AboutView { }
}
