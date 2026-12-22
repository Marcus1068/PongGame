# PingPong Retro

**English** · [Deutsch](README.de.md)

A retro-styled arcade table tennis game built with SwiftUI, SpriteKit, and AVFoundation for **macOS**, **iPhone**, **iPad**, and **Apple TV**.

**Website:** [marcus1068.github.io/PongGame](https://marcus1068.github.io/PongGame/) · **Privacy:** [PRIVACY.md](PRIVACY.md)

![PingPong Retro start screen](docs/images/start-screen.png)

![PingPong Retro on Apple TV at match point](docs/images/apple-tv.png)

## Features

- **1-player, 2-player and Endless modes** - play against the computer, locally with a second player, or practice alone against a wall in Endless, where every return counts and the first miss ends the run; afterwards, play again or go back and pick another mode
- **AI difficulty and behavior styles** - tune the opponent with `Easy`, `Medium`, or `Hard` difficulty plus `Balanced`, `Defensive`, `Aggressive`, or `Mirror` AI styles
- **Custom match rules** - choose score targets, timed matches with sudden-death overtime, an optional two-point lead to win, and whether rally speed boosts are enabled
- **Spin** - move your paddle as you hit the ball and it curves away in that direction; on Medium and Hard the computer spins its shots too
- **Match point drama** - a MATCH POINT banner appears at the serve, and the deciding ball slows down while the view zooms in on it
- **Power-ups** - collect `Paddle Boost`, `Slow Ball`, and `Curve Shot` pickups during long rallies
- **Easy to follow** - the ball draws fading afterimages that grow and change color as speed boosts stack up, light up briefly at each boost, and it pauses at center court for a moment before each serve
- **Replay support** - replay the last point from an in-memory highlight buffer
- **Progression systems** - track lifetime stats, achievements, a local leaderboard, and your best Endless run, synced across devices with iCloud
- **Game Center** - achievements and two leaderboards, for the best Endless run and for total wins, when you are signed in
- **Music, sound, and haptics** - an optional synthwave music loop during matches with its own volume, sound effects with a separate volume, victory, defeat and record jingles, and haptics. All audio is synthesized in code; on iPhone and iPad it mixes with music that is already playing, the game's music stays silent while another app plays, and the Silent switch is respected
- **Retro presentation** - choose between `Synthwave`, `Retro Green CRT`, `Amber Monitor`, and `Minimal Mono` themes, and a subtle court background: `Plain`, `Court Markings`, `CRT Screen`, `Synthwave Grid` (the default), `Reactive Glow`, or `Starfield`
- **Free paddle movement** - an optional setting lets paddles move toward the net as well as up and down, stopping a safe distance from the center line; with touch, mouse, keyboard, remote, or controller
- **Game controllers** - play with a gamepad such as a PlayStation DualSense or an Xbox controller on Apple TV, the Mac, iPhone, and iPad, including the menus; a short message names each controller as it connects, the controls hint below the court switches to it, and controllers vibrate on hits
- **Pause and End Match** - the pause screen offers Resume and End Match, which leaves the match early without recording a result
- **At home on the Mac** - play in a window or in full screen; Settings, Stats, and About open wide with their cards in two columns, and the start screen has its own Quit button
- **Made for Apple TV** - Settings, Stats, and About open full screen and scroll with the remote or a controller, Stats and About in two columns, buttons show a neon ring when selected, and the score sits large at the top of the screen, readable from the couch
- **Accessibility** - VoiceOver announces each point and match point, and Reduce Motion calms the game's effects, including the match point zoom
- **Tips for new players** - short hints introduce spin, free movement, and power-ups after the first matches; later, the app asks once per version for a rating
- **Auto-pause** - a live match pauses when the app goes to the background or, on macOS, when another app takes focus
- **Display-aware layout** - paddles stay clear of the camera area, and on a partially folded dual-screen iPhone the fold becomes the net
- **Localization** - English, German, Spanish, French, and Italian

## Controls

| Platform | Controls |
|----------|----------|
| macOS | Player 1: **W / S** or **↑ / ↓**, or drag with the mouse or trackpad. Player 2: **I / K**. Press **Space** or **Esc** to pause. Full screen can be toggled in Settings, and **Quit** on the start screen closes the game. |
| iOS / iPadOS | Drag on the **right side** for Player 1. In 2-player mode, drag on the **left side** for Player 2. |
| tvOS | Swipe up and down on the Siri Remote's touch surface, like on a trackpad. **Play/Pause** pauses; **Back** pauses and resumes, and leaves the winner screen. Menus use the system focus, so they work with the remote and with any controller. In Settings, up and down pick a setting, left and right change its value, and select switches it. |
| Game controller (all platforms) | Left stick or D-pad moves the paddle; **Menu** (Options on a DualSense) pauses. In a 2-player match the first controller plays on the right and the second on the left. On iPhone and iPad, touch and controllers can be mixed. |
| Keyboard on Apple TV | Same keys as on the Mac: **W / S** or **↑ / ↓**, **I / K** for Player 2, **Space** to pause. |

**Spin**: the speed of your paddle at the moment of the hit decides the spin. Move up while hitting and the ball curves upward, move down and it curves down; a still paddle plays the ball straight. Spin fades during the flight.

**Free paddle movement** (Settings → Gameplay, off by default) adds sideways movement: drag toward the net, push the stick or D-pad left and right, swipe left and right on the Siri Remote, or use **A / D** or **← / →** (Player 2: **J / L**). Each paddle stops 12 % of the court width before the center line, or before the fold of a partially folded dual-screen iPhone, and returns to its baseline at every serve.

With free movement on, the computer opponent moves toward the net as well. How far depends on difficulty and play style. When the ball comes back, Easy holds its position and can be caught out. Medium backs off from steep shots. Hard predicts where the ball will arrive, wall bounces included, and stays only as far forward as it can still reach it from. Defensive hangs back, Aggressive charges the net, and Mirror copies how far forward you stand.

On the Mac, iPhone, and iPad, a controller also runs every screen: the D-pad or left stick moves the highlighted selection, **A** (Cross on a DualSense) activates it, and **B** (Circle) goes back. In Settings, up and down pick a row and left and right change its value. The highlight only appears while a controller is connected.

## Project Structure

All app sources live in `PingPongGame/`; the Xcode project picks up new files in that folder automatically.

**App and state**
- `PongGameApp.swift` - app entry point; sets the iOS audio session
- `ContentView.swift` - app root, loading flow, sheet presentation, auto-pause, music, and tips
- `GameState.swift` - observable state, match flow, and status messages
- `GameState+Scoring.swift`, `MatchScoring.swift` - points, the end score with an optional two-point lead, and match points
- `GameState+Endless.swift`, `EndlessRunResult.swift` - Endless runs and the record
- `GameState+Display.swift`, `GameState+SceneStatus.swift` - derived values for the HUD and overlays, and what the scene reports back
- `GameState+Announcements.swift`, `GameAnnouncement.swift` - VoiceOver announcements
- `GameState+Progress.swift` - match end: lifetime stats, achievements, and leaderboard
- `GameState+Persistence.swift`, `GameState+CloudSync.swift` - saving and loading, and applying changes from other devices
- `GameMode.swift`, `Difficulty.swift`, `AIStyle.swift`, `MatchDuration.swift`, `VisualTheme.swift`, `CourtBackground.swift`, `PowerUpType.swift`, `AchievementID.swift`, `WinnerSide.swift`, `GamePhase.swift` - game options and states
- `GamePreferences.swift`, `PlayerProgress.swift`, `LifetimeStatistics.swift`, `MatchStatistics.swift`, `LeaderboardEntry.swift` - saved settings and stats
- `GameConfig.swift`, `RGBColor.swift` - gameplay constants and theme colors that can be blended
- `PlayerProgress+Merge.swift`, `LifetimeStatistics+Merge.swift` - merge progress arriving from another device
- `GameCenterService.swift`, `GameCenterIDs.swift`, `PlayerProgressReporting.swift` - sign-in, achievements, and leaderboards in Game Center
- `AppLinks.swift`, `AppVersion.swift` - website addresses and the installed version

**Gameplay (SpriteKit)**
- `PongScene.swift` - scene state and the per-frame update loop
- `PongScene+Setup.swift` - node construction, themes, live settings, and phase transitions
- `PongScene+Gameplay.swift` - ball movement, computer AI, paddle hits, speed boosts, banners, and scoring
- `PongScene+Serve.swift` - the short pause at center court before each serve
- `PongScene+Spin.swift`, `BallSpin.swift`, `PaddleMotion.swift` - spin from the paddle's movement and the curve it gives the ball
- `PongScene+MatchFinale.swift` - the match point banner and the slow-motion zoom on the deciding ball
- `PongScene+Endless.swift` - the wall and the rules of an Endless run
- `PongScene+BallTrail.swift`, `BallTrailHistory.swift` - fading afterimages behind the ball
- `PongScene+CourtBackground.swift`, `CourtBackgroundBuilder.swift`, `CourtBackgroundNodes.swift`, `SynthwaveFloor.swift` - the court backgrounds
- `PongScene+Input.swift` - touch input on iOS, keyboard and mouse input on macOS
- `PongScene+Controllers.swift` - gamepad and Siri Remote paddle input on every platform
- `PongScene+ControllerRumble.swift`, `ControllerRumble.swift`, `ControllerRumbleEvent.swift`, `ControllerRumbleTargets.swift` - controller vibration
- `PongScene+Playfield.swift` - the area the ball and paddles stay in; on the Mac it ends below the toolbar
- `PongScene+PaddleZone.swift`, `PaddleZone.swift`, `PaddleEdgeInsets.swift` - how far each paddle may move toward the net, and how far its baseline sits from the wall
- `PongScene+TVInput.swift` - keyboard input and remote move commands on Apple TV
- `PaddleInputMath.swift`, `TouchSurfaceTracker.swift`, `CGVector+Scaling.swift` - stick dead zone, paddle speed, and trackpad-style remote movement
- `PongScene+ReplayPowerUps.swift` - last-point replay and power-ups
- `PongScene+EffectsAudio.swift` - particle effects, synthesized sound effects, and haptics
- `PongScene+ReservedRegions.swift` - camera and fold avoidance
- `PaddleCollision.swift` - swept ball-versus-paddle test, so fast balls cannot skip through a paddle, including one that moves toward the ball
- `MirrorAI.swift` - target for the "Mirror" computer style: copies the player, then follows the incoming ball
- `PongScene+ComputerAdvance.swift`, `ComputerAdvance.swift`, `ComputerAdvanceSituation.swift`, `AIApproachReading.swift` - how far toward the net the computer moves with free movement on
- `BallPrediction.swift`, `BallFlight.swift` - where the ball will cross a line, wall bounces and spin included

**Audio**
- `BackgroundMusicTrack.swift`, `BackgroundMusicNote.swift`, `BackgroundMusicRenderer.swift`, `MusicNoiseGenerator.swift` - the notes of the music loop and how they are turned into sound
- `BackgroundMusicPlayer.swift`, `BackgroundMusicPolicy.swift` - when the music plays, pauses, or stops
- `WinnerJingle.swift`, `JingleRenderer.swift`, `JingleNote.swift`, `PinkNoiseFilter.swift` - synthesized victory, defeat and Endless record jingles for the winner screen

**Interface (SwiftUI)**
- `PongGameView.swift` - SpriteKit host view with score header, HUD, and overlays
- `ScoreHeaderView.swift`, `GameHUDView.swift` - live score, timer, power-up chip, and toolbar
- `ControlsHint.swift`, `BuiltInControlsHint.swift`, `ControlsHintKind.swift` - the controls reminder, which names the keyboard, touch, or the connected controllers
- `ModeSelectionOverlay.swift`, `ModeSelectionParts.swift`, `MatchRuleRow.swift`, `GameModeCard.swift`, `GameModeCardBackground.swift`, `StartScreenSmallButtons.swift`, `SmallCardLabel.swift`, `QuitCardButton.swift` - start screen, with the Settings button and, on the Mac, Quit
- `PauseOverlay.swift`, `PauseEndMatchLabel.swift` - pause screen
- `WinnerOverlay.swift`, `WinnerOverlayParts.swift`, `WinnerHeadlineText.swift`, `WinnerMainButtons.swift`, `WinnerMatchHighlights.swift`, `WinnerCapsuleButtonStyle.swift`, `WinnerCapsuleLabel.swift` - end-of-match screen
- `OptionsView.swift`, `OptionsSection.swift`, `SettingsToggleRow.swift`, `PowerUpsOptionsCard.swift`, `AudioOptionsCard.swift`, `MusicVolumeRow.swift` - settings sheet
- `StatsView.swift`, `StatsHeaderCard.swift`, `StatsLayout.swift` - stats sheet
- `AboutView.swift`, `AboutInfoSection.swift`, `AboutLinksSection.swift`, `AboutLinkButtons.swift`, `AboutLinkButton.swift`, `AboutQRCodeTile.swift`, `QRCode.swift` - about sheet, with QR codes instead of links on Apple TV
- `ActiveSheet.swift`, `ActiveSheetContent.swift`, `SheetDoneToolbarItem.swift` - which sheet is open, and its Done button; on Apple TV it covers the full screen
- `SheetLayout.swift`, `SheetColumns.swift` - sheet sizes, and two columns of cards on the Mac and Apple TV
- `LoadingScreenView.swift` - animated launch screen with a synthesized jingle
- `ScreenReservations.swift` - reserved display regions shared with the SwiftUI layout
- `RetroSheetStyle.swift`, `PressScaleButtonStyle.swift`, `PressScaleButtonLabel.swift`, `FullScreenToggleRow.swift`, `GameWindowFullScreen.swift` - shared styling and the macOS full-screen setting
- `InfoChip.swift`, `ChipFlowLayout.swift` - summary chips that move to the next line instead of breaking mid-word
- `ValueSlider.swift`, `ValueStepper.swift` - sliders, replaced by minus and plus buttons on Apple TV, which has no slider
- `TVRemoteCommands.swift` - what Back and Play/Pause do on each screen of the Apple TV app
- `TVOptionsView.swift`, `TVOptionsRow.swift`, `TVOptionsRowLabel.swift`, `TVOptionsRowButtonStyle.swift`, `OptionsGamepadItem+Display.swift` - the full-screen settings list on Apple TV
- `TVScrollStop.swift`, `TVScreenTitle.swift` - focusable cards that let Stats and About scroll on Apple TV, and their page titles
- `HUDButtonLabel.swift` - the toolbar buttons, with a neon focus ring on Apple TV

**Tips and rating**
- `OnboardingTips.swift`, `OnboardingTipRules.swift`, `OnboardingEventReporting.swift`, `GameState+Onboarding.swift` - when each tip appears
- `SpinTip.swift`, `FreeMovementTip.swift`, `PowerUpTip.swift`, `StartScreenTip.swift`, `TVTipViewStyle.swift` - the tips
- `ReviewPrompt.swift`, `ReviewRequestModifier.swift` - when the app asks for a rating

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
- `docs/appstore/` - App Store texts and screenshots; `docs/GameCenter.md` and `docs/appstore/game-center/` - the Game Center setup and artwork
- `tools/GameCenterArt/` - the script that draws the Game Center artwork

## Persistence and iCloud Sync

Settings, statistics, achievements, and leaderboard entries are saved locally in `UserDefaults` and mirrored to iCloud key-value storage (`NSUbiquitousKeyValueStore`).

- The app target has the iCloud key-value storage entitlement (`PingPongRetro.entitlements`).
- At launch the iCloud copy is preferred when one exists.
- While the app runs, changes arriving from another device are applied immediately: settings take the other device's values, and progress is merged (achievements combined, matches combined by id, and the higher value of each lifetime total).
- Without an iCloud account everything keeps working locally.

When a player is signed in to Game Center, unlocked achievements, the best Endless run, and the number of wins are also reported there. Without Game Center nothing changes in the game.

## Privacy

The app collects no personal data. It has no accounts, ads, analytics, or tracking, and no network code of its own; the only data that leaves the device is the iCloud key-value sync above and, if you use Game Center, your achievements and leaderboard scores. See [PRIVACY.md](PRIVACY.md) for the full policy.

## Requirements

- Xcode 26.2 or later
- Swift 6 language mode with main-actor default isolation
- macOS 26.2+ / iOS 26.2+ / iPadOS 26.2+ / tvOS 26.2+
- An Apple developer team for signing, because of the iCloud entitlement

## Building and Testing

Open `PingPongRetro.xcodeproj` in Xcode, choose a macOS, iPhone, iPad, or Apple TV destination, and press **Run**.

- The `PongGame` scheme runs the app in English; `PongGameDeutsch` runs it in German.
- Press **⌘U** to run the unit tests in `PingPongRetroTests/`. They use Swift Testing and cover match flow, scoring with the two-point lead and match points, the match point finale, Endless runs, spin, the music loop, timers, status messages, achievements, saved data from older versions, paddle collisions and zones, replays, the Mirror AI, the computer's free movement and ball prediction, cloud-sync merging, screen layout, the controls hint, controller and remote input, and controller menu navigation. The tests run on the Mac and on an iPhone or iPad simulator, but not on Apple TV.
- The Apple TV Simulator doesn't pass a controller connected to the Mac through to the app. Test controllers on a real Apple TV, or on the Mac.
- Run `swiftlint` in the project folder before committing. `.swiftlint.yml` limits it to the app and test sources; the project currently has no warnings.

## License

Licensed under the Apache License, Version 2.0. See [LICENSE.md](LICENSE.md).

© 2026 Marcus Deuß
