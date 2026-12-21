# PingPong Retro

**English** · [Deutsch](README.de.md)

A retro-styled arcade table tennis game built with SwiftUI, SpriteKit, and AVFoundation for **macOS**, **iPhone**, **iPad**, and **Apple TV**.

**Website:** [marcus1068.github.io/PongGame](https://marcus1068.github.io/PongGame/) · **Privacy:** [PRIVACY.md](PRIVACY.md)

![PingPong Retro start screen](docs/images/start-screen.png)

![PingPong Retro on Apple TV, with both paddles moved toward the net](docs/images/apple-tv.png)

## Features

- **1-player and 2-player modes** - play against the computer or locally with a second player
- **AI difficulty and behavior styles** - tune the opponent with `Easy`, `Medium`, or `Hard` difficulty plus `Balanced`, `Defensive`, `Aggressive`, or `Mirror` AI styles
- **Custom match rules** - choose score targets, timed matches with sudden-death overtime, and whether rally speed boosts are enabled
- **Power-ups** - collect `Paddle Boost`, `Slow Ball`, and `Curve Shot` pickups during long rallies
- **Replay support** - replay the last point from an in-memory highlight buffer
- **Progression systems** - track lifetime stats, achievements, and a local leaderboard, synced across devices with iCloud
- **Audio and haptics controls** - toggle sound effects, adjust volume, and enable haptics. All sounds are synthesized in code; on iPhone and iPad they mix with music that is already playing and respect the Silent switch
- **Retro presentation** - choose between `Synthwave`, `Retro Green CRT`, `Amber Monitor`, and `Minimal Mono` themes with matching gameplay colors, particle effects, and arcade presentation
- **Free paddle movement** - an optional setting lets paddles move toward the net as well as up and down, stopping a safe distance from the center line; with touch, mouse, keyboard, remote, or controller
- **Game controllers** - play with a gamepad such as a PlayStation DualSense or an Xbox controller on Apple TV, the Mac, iPhone, and iPad, including the menus; a short message names each controller as it connects
- **Pause and End Match** - the pause screen offers Resume and End Match, which leaves the match early without recording a result
- **Made for Apple TV** - Settings, Stats, and About open full screen and scroll with the remote or a controller, buttons show a neon ring when selected, and the score sits large at the top of the screen, readable from the couch
- **Auto-pause** - a live match pauses when the app goes to the background or, on macOS, when another app takes focus
- **Display-aware layout** - paddles stay clear of the camera area, and on a partially folded dual-screen iPhone the fold becomes the net
- **Localization** - English, German, Spanish, French, and Italian

## Controls

| Platform | Controls |
|----------|----------|
| macOS | Player 1: **W / S** or **↑ / ↓**, or drag with the mouse or trackpad. Player 2: **I / K**. Press **Space** or **Esc** to pause. Full screen can be toggled in Settings. |
| iOS / iPadOS | Drag on the **right side** for Player 1. In 2-player mode, drag on the **left side** for Player 2. |
| tvOS | Swipe up and down on the Siri Remote's touch surface, like on a trackpad. **Play/Pause** pauses; **Back** pauses and resumes, and leaves the winner screen. Menus use the system focus, so they work with the remote and with any controller. In Settings, up and down pick a setting, left and right change its value, and select switches it. |
| Game controller (all platforms) | Left stick or D-pad moves the paddle; **Menu** (Options on a DualSense) pauses. In a 2-player match the first controller plays on the right and the second on the left. On iPhone and iPad, touch and controllers can be mixed. |
| Keyboard on Apple TV | Same keys as on the Mac: **W / S** or **↑ / ↓**, **I / K** for Player 2, **Space** to pause. |

**Free paddle movement** (Settings → Gameplay, off by default) adds sideways movement: drag toward the net, push the stick or D-pad left and right, swipe left and right on the Siri Remote, or use **A / D** or **← / →** (Player 2: **J / L**). Each paddle stops 12 % of the court width before the center line, or before the fold of a partially folded dual-screen iPhone, and returns to its baseline at every serve.

With free movement on, the computer opponent moves toward the net as well. How far depends on difficulty and play style. When the ball comes back, Easy holds its position and can be caught out. Medium backs off from steep shots. Hard predicts where the ball will arrive, wall bounces included, and stays only as far forward as it can still reach it from. Defensive hangs back, Aggressive charges the net, and Mirror copies how far forward you stand.

On the Mac, iPhone, and iPad, a controller also runs every screen: the D-pad or left stick moves the highlighted selection, **A** (Cross on a DualSense) activates it, and **B** (Circle) goes back. In Settings, up and down pick a row and left and right change its value. The highlight only appears while a controller is connected.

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
- `PongScene+Input.swift` - touch input on iOS, keyboard and mouse input on macOS
- `PongScene+Controllers.swift` - gamepad and Siri Remote paddle input on every platform
- `PongScene+PaddleZone.swift`, `PaddleZone.swift` - how far each paddle may move toward the net
- `PongScene+TVInput.swift` - keyboard input and remote move commands on Apple TV
- `PaddleInputMath.swift`, `TouchSurfaceTracker.swift` - stick dead zone, paddle speed, and trackpad-style remote movement
- `PongScene+ReplayPowerUps.swift` - last-point replay and power-ups
- `PongScene+EffectsAudio.swift` - particle effects, synthesized sound effects, and haptics
- `PongScene+ReservedRegions.swift` - camera and fold avoidance
- `PaddleCollision.swift` - swept ball-versus-paddle test, so fast balls cannot skip through a paddle, including one that moves toward the ball
- `MirrorAI.swift` - target for the "Mirror" computer style: copies the player, then follows the incoming ball
- `PongScene+ComputerAdvance.swift`, `ComputerAdvance.swift`, `ComputerAdvanceSituation.swift`, `AIApproachReading.swift` - how far toward the net the computer moves with free movement on
- `BallPrediction.swift` - where the ball will cross a line, wall bounces included

**Interface (SwiftUI)**
- `PongGameView.swift` - SpriteKit host view with score header, HUD, and overlays
- `ScoreHeaderView.swift`, `GameHUDView.swift` - live score, timer, power-up chip, and toolbar
- `ModeSelectionOverlay.swift`, `ModeSelectionParts.swift`, `GameModeCard.swift` - start screen
- `PauseOverlay.swift`, `PauseEndMatchLabel.swift`, `WinnerOverlay.swift`, `WinnerOverlayParts.swift`, `WinnerCapsuleButtonStyle.swift` - pause and end-of-match screens
- `WinnerJingle.swift`, `JingleRenderer.swift` - synthesized victory, defeat and Endless record jingles for the winner screen
- `OptionsView.swift`, `OptionsSection.swift`, `SettingsToggleRow.swift`, `PowerUpsOptionsCard.swift` - settings sheet
- `StatsView.swift`, `AboutView.swift` - stats and about sheets
- `ActiveSheet.swift`, `ActiveSheetContent.swift` - which sheet is open; on Apple TV it covers the full screen
- `LoadingScreenView.swift` - animated launch screen with a synthesized jingle
- `ScreenReservations.swift` - reserved display regions shared with the SwiftUI layout
- `RetroSheetStyle.swift`, `PressScaleButtonStyle.swift`, `FullScreenToggleRow.swift` - shared styling and the macOS full-screen setting
- `InfoChip.swift`, `ChipFlowLayout.swift` - summary chips that move to the next line instead of breaking mid-word
- `ValueSlider.swift`, `ValueStepper.swift` - sliders, replaced by minus and plus buttons on Apple TV, which has no slider
- `TVRemoteCommands.swift` - what Back and Play/Pause do on each screen of the Apple TV app
- `TVOptionsView.swift`, `TVOptionsRow.swift`, `TVOptionsRowLabel.swift`, `TVOptionsRowButtonStyle.swift`, `OptionsGamepadItem+Display.swift` - the full-screen settings list on Apple TV
- `TVScrollStop.swift`, `TVScreenTitle.swift` - focusable cards that let Stats and About scroll on Apple TV, and their page titles
- `SettingsCardLabel.swift`, `HUDButtonLabel.swift` - the Settings and toolbar buttons, with a neon focus ring on Apple TV

**Controller menus and notices**
- `GamepadMenuInput.swift`, `GamepadMenuReader.swift`, `GamepadMenuCommand.swift`, `GamepadMenuEvent.swift` - read the controller on the Mac, iPhone, and iPad and turn it into menu commands with key repeat
- `GamepadCommandModifier.swift`, `GamepadTargetModifier.swift`, `GamepadEnvironment.swift`, `GamepadHighlightRing.swift`, `GamepadRing.swift` - deliver the commands to the screen in front and draw the selection highlight
- `MenuNavigation.swift`, `StartScreenTarget.swift`, `PauseMenuTarget.swift`, `WinnerTarget.swift` - how the selection moves on each screen
- `OptionsGamepadItem.swift`, `OptionsGamepadControl.swift`, `View+OptionsGamepadRow.swift` - changing settings with a controller
- `ControllerConnectionMonitor.swift`, `ControllerConnectedToast.swift`, `ControllerNotice.swift` - the "controller connected" message

**Resources**
- `Localizable.xcstrings` - all user-facing text in five languages
- `PrivacyInfo.xcprivacy` - privacy manifest: no tracking, no collected data, `UserDefaults` used only for the app's own data
- `../PingPongRetro-Info.plist` - game controller support, applied to the Apple TV build only

**Outside the app**
- `PingPongRetroTests/` - unit tests
- `docs/` - the marketing website served by GitHub Pages, including the privacy policy page; the German pages are in `docs/de/`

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
- macOS 26.2+ / iOS 26.2+ / iPadOS 26.2+ / tvOS 26.2+
- An Apple developer team for signing, because of the iCloud entitlement

## Building and Testing

Open `PingPongRetro.xcodeproj` in Xcode, choose a macOS, iPhone, iPad, or Apple TV destination, and press **Run**.

- The `PongGame` scheme runs the app in English; `PongGameDeutsch` runs it in German.
- Press **⌘U** to run the unit tests in `PingPongRetroTests/`. They use Swift Testing and cover match flow, scoring, timers, status messages, achievements, saved data from older versions, paddle collisions and zones, replays, the Mirror AI, the computer's free movement and ball prediction, cloud-sync merging, screen layout, controller and remote input, and controller menu navigation. The test target runs on iOS, so choose an iPhone or iPad simulator to run them.
- The Apple TV Simulator doesn't pass a controller connected to the Mac through to the app. Test controllers on a real Apple TV, or on the Mac.
- Run `swiftlint` in the project folder before committing. `.swiftlint.yml` limits it to the app and test sources; the project currently has no warnings.

## License

Licensed under the Apache License, Version 2.0. See [LICENSE.md](LICENSE.md).

© 2026 Marcus Deuß
