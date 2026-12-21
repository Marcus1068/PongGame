// OptionsView.swift
//
// Settings sheet for PingPong Retro. This view exposes the persisted match,
// visual, gameplay, power-up, and audio preferences stored in `GameState`
// through controls bound directly to the shared observable state.

import SwiftUI

/// Settings sheet that lets players tune the current game configuration without
/// leaving the retro dashboard flow.
struct OptionsView: View {
    @Bindable var gameState: GameState
    let onDismiss: () -> Void

    @Environment(GamepadMenuInput.self) private var gamepad: GamepadMenuInput?
    /// The controller selection, once the player has moved it.
    @State private var gamepadSelection: OptionsGamepadItem?
    @State private var scrollPosition = ScrollPosition(idType: OptionsGamepadItem.Section.self)

    private let summaryColumns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    heroCard

                    LazyVGrid(columns: summaryColumns, spacing: 12) {
                        summaryCard(title: "Target Score", value: "\(gameState.maxScore)", symbol: "target")
                        summaryCard(title: "Match Duration", value: gameState.matchDuration.title, symbol: "timer")
                        summaryCard(title: "Difficulty", value: gameState.difficulty.title, symbol: "dial.high")
                        summaryCard(title: "AI Style", value: gameState.aiStyle.title, symbol: "brain")
                    }

                    visualsCard
                        .id(OptionsGamepadItem.Section.visuals)
                    matchRulesCard
                        .id(OptionsGamepadItem.Section.matchRules)
                    gameplayCard
                        .id(OptionsGamepadItem.Section.gameplay)
                    PowerUpsOptionsCard(gameState: gameState)
                        .id(OptionsGamepadItem.Section.powerUps)
                    audioCard
                        .id(OptionsGamepadItem.Section.audio)
                }
                .scrollTargetLayout()
                .padding(20)
                .frame(maxWidth: 760, alignment: .leading)
                .frame(maxWidth: .infinity)
            }
            .scrollPosition($scrollPosition)
            .background(RetroSheetBackground())
            .navigationTitle("Settings")
            .toolbar {
                SheetDoneToolbarItem(onDismiss: onDismiss)
            }
        }
        .preferredColorScheme(.dark)
        .environment(\.gamepadSelection, shownSelection)
        .onGamepadCommand(perform: handle)
    }

    private var heroCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Game Setup", systemImage: "slider.horizontal.3")
                .font(.title2.bold())
                .foregroundStyle(.white)

            Text("Adjust visuals, rules, difficulty, power-ups, and audio without losing the retro dashboard feel.")
                .foregroundStyle(.retroBodyText)

            ChipFlowLayout {
                InfoChip(verbatim: gameState.visualTheme.title, symbol: "paintpalette.fill")
                InfoChip(
                    verbatim: gameState.isSpeedBoostEnabled
                        ? String(localized: "Boosts On")
                        : String(localized: "Boosts Off"),
                    symbol: "bolt"
                )
                InfoChip(
                    verbatim: gameState.isSoundEnabled ? String(localized: "Sound On") : String(localized: "Muted"),
                    symbol: "speaker.wave.2.fill"
                )
            }
        }
        .padding(20)
        .background(RetroCardBackground(colors: gameState.visualTheme.previewGradientColors))
    }

    private var visualsCard: some View {
        OptionsSection(title: "Visuals") {
            VStack(alignment: .leading, spacing: 14) {
                pickerRow(title: "Theme") {
                    Picker("Theme", selection: $gameState.visualTheme) {
                        ForEach(VisualTheme.allCases) { theme in
                            Text(theme.title).tag(theme)
                        }
                    }
                    .pickerStyle(.menu)

                    Text(gameState.visualTheme.detail)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                .optionsGamepadRow(.theme)
                VStack(alignment: .leading, spacing: 10) {
                    Text(.courtBackgroundTitle)
                        .font(.headline)
                    Picker(selection: $gameState.courtBackground) {
                        ForEach(CourtBackground.allCases) { background in
                            Text(background.title).tag(background)
                        }
                    } label: {
                        Text(.courtBackgroundTitle)
                    }
                    .pickerStyle(.menu)

                    Text(gameState.courtBackground.detail)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                .optionsGamepadRow(.courtBackground)
                SettingsToggleRow(
                    title: "Enable Haptics",
                    subtitle: "Use tactile feedback on supported devices.",
                    isOn: $gameState.isHapticsEnabled
                )
                .optionsGamepadRow(.haptics)
                #if os(macOS)
                FullScreenToggleRow()
                    .optionsGamepadRow(.fullScreen)
                #endif
            }
        }
    }

    private var matchRulesCard: some View {
        OptionsSection(title: "Match Rules") {
            VStack(alignment: .leading, spacing: 16) {
                pickerRow(title: "End Score") {
                    Picker("End Score", selection: $gameState.maxScore) {
                        ForEach(OptionsGamepadControl.endScores, id: \.self) { score in
                            Text("\(score)").tag(score)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                .optionsGamepadRow(.endScore)

                pickerRow(title: "Match Duration") {
                    Picker("Match Duration", selection: $gameState.matchDuration) {
                        ForEach(MatchDuration.allCases) { duration in
                            Text(duration.title).tag(duration)
                        }
                    }
                }
                .optionsGamepadRow(.matchDuration)

                SettingsToggleRow(
                    title: "Rally Speed Boosts",
                    subtitle: "Increase rally intensity every few alternating hits.",
                    isOn: $gameState.isSpeedBoostEnabled
                )
                .optionsGamepadRow(.speedBoosts)
            }
        }
    }

    private var gameplayCard: some View {
        OptionsSection(title: "Gameplay") {
            VStack(alignment: .leading, spacing: 16) {
                pickerRow(title: "Difficulty") {
                    Picker("Difficulty", selection: $gameState.difficulty) {
                        ForEach(Difficulty.allCases) { level in
                            Text(level.localizedTitle).tag(level)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                .optionsGamepadRow(.difficulty)

                pickerRow(title: "AI Style") {
                    Picker("AI Style", selection: $gameState.aiStyle) {
                        ForEach(AIStyle.allCases) { style in
                            Text(style.title).tag(style)
                        }
                    }
                }
                .optionsGamepadRow(.aiStyle)

                VStack(alignment: .leading, spacing: 10) {
                    Text("Base Ball Speed")
                        .font(.headline)

                    HStack(spacing: 10) {
                        Image(systemName: "tortoise.fill")
                            .foregroundStyle(.secondary)
                        ValueSlider(
                            value: $gameState.ballSpeed,
                            range: OptionsGamepadControl.ballSpeedRange,
                            sliderStep: OptionsGamepadControl.ballSpeedStep,
                            buttonStep: OptionsGamepadControl.ballSpeedStep
                        )
                            .accessibilityLabel("Base Ball Speed")
                        Image(systemName: "hare.fill")
                            .foregroundStyle(.secondary)
                        Text("\(gameState.ballSpeed, format: .number.precision(.fractionLength(1)))x")
                            .font(.body.monospacedDigit())
                            .foregroundStyle(.secondary)
                            .frame(width: 44)
                    }

                    Text("Sets the baseline pace before boosts and power-ups kick in.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                .optionsGamepadRow(.ballSpeed)

                SettingsToggleRow(
                    title: .freeMovementTitle,
                    detail: .freeMovementDetail,
                    isOn: $gameState.isFreeMovementEnabled
                )
                .optionsGamepadRow(.freeMovement)
            }
        }
    }

    private var audioCard: some View {
        OptionsSection(title: "Audio") {
            VStack(alignment: .leading, spacing: 14) {
                SettingsToggleRow(
                    title: "Sound Effects",
                    subtitle: "Enable synthesized paddle hits, wall bounces, and celebration sounds.",
                    isOn: $gameState.isSoundEnabled
                )
                .optionsGamepadRow(.sound)

                VStack(alignment: .leading, spacing: 10) {
                    Text("Volume")
                        .font(.headline)

                    ValueSlider(value: $gameState.soundVolume, range: 0 ... 1, buttonStep: 0.1)
                        .accessibilityLabel("Volume")
                        .disabled(!gameState.isSoundEnabled)

                    Text(
                        gameState.isSoundEnabled
                            ? "\(Int((gameState.soundVolume * 100).rounded()))%"
                            : String(localized: "Muted")
                    )
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                .optionsGamepadRow(.volume)
            }
        }
    }

    /// Reusable builder helpers below keep the sheet's dashboard cards, rows,
    /// and tags visually consistent while each section focuses on its content.
    private func summaryCard(title: LocalizedStringKey, value: String, symbol: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(title, systemImage: symbol)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.retroBodyText)

            Text(value)
                .font(.system(.title2, design: .rounded, weight: .bold))
                .foregroundStyle(.white)
                .minimumScaleFactor(0.85)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(RetroCardBackground(colors: [.white.opacity(0.14), .white.opacity(0.08)]))
    }

    private func pickerRow<Content: View>(title: LocalizedStringKey, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.headline)
            content()
        }
    }

}

// MARK: - Game controller

extension OptionsView {
    /// The highlighted row: the first one until the player moves, and nothing
    /// without a controller.
    private var shownSelection: OptionsGamepadItem? {
        guard gamepad?.isConnected == true else { return nil }
        let items = OptionsGamepadControl.items(for: gameState)
        if let gamepadSelection, items.contains(gamepadSelection) { return gamepadSelection }
        return items.first
    }

    /// Up and down pick a row and scroll its card into view, left and right
    /// change the value, A flips or advances it, and B or Menu closes.
    private func handle(_ command: GamepadMenuCommand) {
        let items = OptionsGamepadControl.items(for: gameState)
        switch command {
        case .moveUp, .moveDown:
            let selection = MenuNavigation.moved(from: shownSelection, by: command == .moveUp ? -1 : 1, in: items)
            gamepadSelection = selection
            if let selection {
                withAnimation(.easeOut(duration: 0.2)) {
                    scrollPosition.scrollTo(id: selection.section, anchor: .center)
                }
            }
        case .moveLeft, .moveRight:
            guard let selection = shownSelection else { return }
            let step = command == .moveLeft ? -1 : 1
            if selection == .fullScreen {
                setFullScreen(step > 0)
            } else {
                OptionsGamepadControl.adjust(selection, by: step, in: gameState)
            }
        case .activate:
            guard let selection = shownSelection else { return }
            if selection == .fullScreen {
                toggleFullScreen()
            } else {
                OptionsGamepadControl.activate(selection, in: gameState)
            }
        case .back, .menu:
            onDismiss()
        }
    }

    /// Enters or leaves full screen; the Full Screen switch follows the window.
    private func setFullScreen(_ isOn: Bool) {
        #if os(macOS)
        guard let window = FullScreenToggleRow.gameWindow,
              window.styleMask.contains(.fullScreen) != isOn else { return }
        window.toggleFullScreen(nil)
        #endif
    }

    private func toggleFullScreen() {
        #if os(macOS)
        FullScreenToggleRow.gameWindow?.toggleFullScreen(nil)
        #endif
    }
}

#Preview {
    OptionsView(gameState: GameState()) { }
}
