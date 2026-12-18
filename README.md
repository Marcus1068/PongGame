# PingPong Retro

A retro-styled arcade table tennis game built with SwiftUI, SpriteKit, and AVFoundation for **macOS**, **iPhone**, and **iPad**.

**Website:** [marcus1068.github.io/PongGame](https://marcus1068.github.io/PongGame/) · **Privacy:** [PRIVACY.md](PRIVACY.md)

![PingPong Retro start screen](docs/images/start-screen.png)

## Features

- **1-player and 2-player modes** - play against the computer or locally with a second player
- **AI difficulty and behavior styles** - tune the opponent with `Easy`, `Medium`, or `Hard` difficulty plus `Balanced`, `Defensive`, `Aggressive`, or `Mirror` AI styles
- **Custom match rules** - choose score targets, timed matches with sudden-death overtime, and whether rally speed boosts are enabled
- **Power-ups** - collect `Paddle Boost`, `Slow Ball`, and `Curve Shot` pickups during long rallies
- **Replay support** - replay the last point from an in-memory highlight buffer
- **Progression systems** - track lifetime stats, achievements, and a local leaderboard, synced across devices with iCloud
- **Audio and haptics controls** - toggle sound effects, adjust volume, and enable haptics. All sounds are synthesized in code; on iPhone and iPad they mix with music that is already playing and respect the Silent switch
- **Retro presentation** - choose between `Synthwave`, `Retro Green CRT`, `Amber Monitor`, and `Minimal Mono` themes with matching gameplay colors, particle effects, and arcade presentation
- **Auto-pause** - a live match pauses when the app goes to the background or, on macOS, when another app takes focus
- **Display-aware layout** - paddles stay clear of the camera area, and on a partially folded dual-screen iPhone the fold becomes the net
- **Localization** - English, German, Spanish, French, and Italian

## Controls

| Platform | Controls |
|----------|----------|
| macOS | Player 1: **W / S** or **↑ / ↓**. Player 2: **I / K**. Press **Space** or **Esc** to pause. Full screen can be toggled in Settings. |
| iOS / iPadOS | Drag on the **right side** for Player 1. In 2-player mode, drag on the **left side** for Player 2. |

## Project Structure

All app sources live in `PingPongGame/`; the Xcode project picks up new files in that folder automatically.

**App and state**
- `PongGameApp.swift` - app entry point; sets the iOS audio session
- `ContentView.swift` - app root, loading flow, sheet presentation, and auto-pause
- `GameState.swift` - observable state, match flow, and status messages
- `GameState+Display.swift` - derived values for the HUD and overlays, such as the formatted timer
- `GameState+Progress.swift` - match end: lifetime stats, achievements, and leaderboard
- `GameState+Persistence.swift`, `GameState+CloudSync.swift` - saving and loading, and applying changes from other devices
- `GameMode.swift`, `Difficulty.swift`, `AIStyle.swift`, `MatchDuration.swift`, `VisualTheme.swift`, `PowerUpType.swift`, `AchievementID.swift`, `WinnerSide.swift`, `GamePhase.swift` - game options and states
- `GamePreferences.swift`, `PlayerProgress.swift`, `LifetimeStatistics.swift`, `MatchStatistics.swift`, `LeaderboardEntry.swift` - saved settings and stats
- `GameConfig.swift` - gameplay constants
- `PlayerProgress+Merge.swift`, `LifetimeStatistics+Merge.swift` - merge progress arriving from another device

**Gameplay (SpriteKit)**
- `PongScene.swift` - scene state and the per-frame update loop
- `PongScene+Setup.swift` - node construction, themes, live settings, and phase transitions
- `PongScene+Gameplay.swift` - ball movement, computer AI, paddle hits, speed boosts, and scoring
- `PongScene+Input.swift` - touch input on iOS and keyboard input on macOS
- `PongScene+ReplayPowerUps.swift` - last-point replay and power-ups
- `PongScene+EffectsAudio.swift` - particle effects, synthesized sound effects, and haptics
- `PongScene+ReservedRegions.swift` - camera and fold avoidance
- `PaddleCollision.swift` - swept ball-versus-paddle test, so fast balls cannot skip through a paddle
- `MirrorAI.swift` - target for the "Mirror" computer style: copies the player, then follows the incoming ball

**Interface (SwiftUI)**
- `PongGameView.swift` - SpriteKit host view with score header, HUD, and overlays
- `ScoreHeaderView.swift`, `GameHUDView.swift` - live score, timer, power-up chip, and toolbar
- `ModeSelectionOverlay.swift`, `ModeSelectionParts.swift`, `GameModeCard.swift` - start screen
- `PauseOverlay.swift`, `WinnerOverlay.swift`, `WinnerOverlayParts.swift`, `WinnerCapsuleButtonStyle.swift` - pause and end-of-match screens
- `CrowdCheer.swift` - synthesized crowd cheer and fanfare for the winner screen
- `OptionsView.swift`, `OptionsSection.swift`, `SettingsToggleRow.swift`, `PowerUpsOptionsCard.swift` - settings sheet
- `StatsView.swift`, `AboutView.swift` - stats and about sheets
- `LoadingScreenView.swift` - animated launch screen with a synthesized jingle
- `ScreenReservations.swift` - reserved display regions shared with the SwiftUI layout
- `RetroSheetStyle.swift`, `PressScaleButtonStyle.swift`, `FullScreenToggleRow.swift` - shared styling and the macOS full-screen setting
- `InfoChip.swift`, `ChipFlowLayout.swift` - summary chips that move to the next line instead of breaking mid-word

**Resources**
- `Localizable.xcstrings` - all user-facing text in five languages
- `PrivacyInfo.xcprivacy` - privacy manifest: no tracking, no collected data, `UserDefaults` used only for the app's own data

**Outside the app**
- `PingPongRetroTests/` - unit tests
- `docs/` - the marketing website served by GitHub Pages, including the privacy policy page

## Persistence and iCloud Sync

Settings, statistics, achievements, and leaderboard entries are saved locally in `UserDefaults` and mirrored to iCloud key-value storage (`NSUbiquitousKeyValueStore`).

- The app target has the iCloud key-value storage entitlement (`PingPongRetro.entitlements`).
- At launch the iCloud copy is preferred when one exists.
- While the app runs, changes arriving from another device are applied immediately: settings take the other device's values, and progress is merged (achievements combined, matches combined by id, and the higher value of each lifetime total).
- Without an iCloud account everything keeps working locally.

## Privacy

The app collects no personal data. It has no accounts, ads, analytics, or tracking, and no network code of its own; the only data that leaves the device is the iCloud key-value sync above. See [PRIVACY.md](PRIVACY.md) for the full policy.

## Requirements

- Xcode 26.2 or later
- Swift 6 language mode with main-actor default isolation
- macOS 26.2+ / iOS 26.2+ / iPadOS 26.2+
- An Apple developer team for signing, because of the iCloud entitlement

## Building and Testing

Open `PingPongRetro.xcodeproj` in Xcode, choose a macOS, iPhone, or iPad destination, and press **Run**.

- The `PongGame` scheme runs the app in English; `PongGameDeutsch` runs it in German.
- Press **⌘U** to run the unit tests in `PingPongRetroTests/`. They use Swift Testing and cover match flow, scoring, timers, status messages, achievements, saved data from older versions, paddle collisions, replays, the Mirror AI, cloud-sync merging, and screen layout.
- Run `swiftlint` in the project folder before committing. `.swiftlint.yml` limits it to the app and test sources; the project currently has no warnings.

## License

Licensed under the Apache License, Version 2.0. See [LICENSE.md](LICENSE.md).

© 2026 Marcus Deuß
