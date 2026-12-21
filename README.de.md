# PingPong Retro

[English](README.md) · **Deutsch**

Ein Arcade-Tischtennisspiel im Retro-Stil, gebaut mit SwiftUI, SpriteKit und AVFoundation für **macOS**, **iPhone**, **iPad** und **Apple TV**.

**Website:** [marcus1068.github.io/PongGame/de](https://marcus1068.github.io/PongGame/de/) · **Datenschutz:** [PRIVACY.de.md](PRIVACY.de.md)

![Startbildschirm von PingPong Retro](docs/images/de/start-screen.png)

![PingPong Retro auf dem Apple TV, beide Schläger Richtung Netz vorgerückt](docs/images/de/apple-tv.png)

## Funktionen

- **1-Spieler-, 2-Spieler- und Endlos-Modus** - gegen den Computer, lokal mit einem zweiten Spieler oder allein gegen eine Wand im Endlos-Modus, in dem jeder Rückschlag zählt und der erste Fehler den Lauf beendet; danach spielst du gleich noch einmal oder wählst einen anderen Modus
- **Schwierigkeitsgrade und Spielstile der KI** - stell den Gegner mit `Leicht`, `Mittel` oder `Schwer` und den Stilen `Ausgewogen`, `Defensiv`, `Aggressiv` oder `Spiegelnd` ein
- **Eigene Matchregeln** - Zielpunktzahl, Zeitmatches mit Verlängerung, in der der nächste Punkt entscheidet, wahlweise zwei Punkte Vorsprung zum Sieg und wahlweise Tempoboosts im Ballwechsel
- **Spin** - bewegst du den Schläger beim Treffer, zieht der Ball in diese Richtung davon; auf `Mittel` und `Schwer` schneidet auch der Computer seine Bälle an
- **Matchball-Spannung** - beim Aufschlag erscheint ein MATCHBALL-Banner, und der entscheidende Ball läuft in Zeitlupe, während das Bild heranzoomt
- **Power-ups** - sammle in langen Ballwechseln `Paddle-Boost`, `Langsamer Ball` und `Kurvenschuss`
- **Gut zu verfolgen** - der Ball zieht verblassende Nachbilder hinter sich her, die mit jedem Tempoboost länger werden und die Farbe wechseln, und vor jedem Aufschlag wartet er kurz in der Feldmitte
- **Wiederholung** - spiel den letzten Punkt aus einem Highlight-Puffer im Speicher noch einmal ab
- **Fortschritt** - Gesamtstatistik, Erfolge, eine lokale Bestenliste und dein bester Endlos-Lauf, per iCloud auf allen Geräten abgeglichen
- **Game Center** - Erfolge und zwei Bestenlisten, für den besten Endlos-Lauf und für die Zahl der Siege, wenn du angemeldet bist
- **Musik, Ton und Haptik** - eine optionale Synthwave-Musikschleife während des Matches mit eigener Lautstärke, Soundeffekte mit eigener Lautstärke, Melodien für Sieg, Niederlage und Rekord sowie Haptik. Alle Töne werden im Code erzeugt; auf iPhone und iPad mischen sie sich mit laufender Musik, die Spielmusik bleibt still, solange eine andere App Ton abspielt, und der Stummmodus wird beachtet
- **Retro-Look** - wähle zwischen den Themen `Synthwave`, `Retro-Grün-CRT`, `Bernsteinmonitor` und `Minimal Monochrom` und einem dezenten Spielfeld-Hintergrund: `Schlicht`, `Spielfeld-Markierungen`, `Röhrenbildschirm`, `Synthwave-Gitter` (Standard), `Reagierender Hintergrund` oder `Sternenfeld`
- **Freie Schlägerbewegung** - eine optionale Einstellung, mit der sich die Schläger auch Richtung Netz bewegen, mit sicherem Abstand zur Mittellinie; per Touch, Maus, Tastatur, Fernbedienung oder Controller. Der Computer rückt dann ebenfalls vor
- **Game-Controller** - spiel mit einem Gamepad wie dem PlayStation DualSense oder einem Xbox-Controller auf Apple TV, Mac, iPhone und iPad, auch in den Menüs; eine kurze Meldung nennt jeden Controller, sobald er verbunden ist, der Steuerungshinweis unter dem Spielfeld stellt sich darauf ein, und Controller vibrieren bei Treffern
- **Pause und Match beenden** - der Pausenbildschirm bietet „Fortsetzen“ und „Match beenden“, womit du ein Match vorzeitig verlässt, ohne dass ein Ergebnis gespeichert wird
- **Auf dem Mac zu Hause** - spiel im Fenster oder im Vollbild; Einstellungen, Statistik und Info öffnen sich breit mit ihren Karten in zwei Spalten, und der Startbildschirm hat einen eigenen Beenden-Knopf
- **Für Apple TV gemacht** - Einstellungen, Statistik und Info öffnen sich im Vollbild und lassen sich mit Fernbedienung oder Controller durchblättern, Statistik und Info in zwei Spalten, ausgewählte Schaltflächen bekommen einen Neonring, und der Punktestand steht groß oben, gut lesbar vom Sofa aus
- **Bedienungshilfen** - VoiceOver sagt jeden Punkt und jeden Matchball an, und „Bewegung reduzieren“ beruhigt die Effekte des Spiels, auch den Matchball-Zoom
- **Tipps für Einsteiger** - kurze Hinweise stellen nach den ersten Matches Spin, freie Bewegung und Power-ups vor; später bittet die App einmal pro Version um eine Bewertung
- **Automatische Pause** - ein laufendes Match pausiert, wenn die App in den Hintergrund geht oder auf dem Mac eine andere App in den Vordergrund kommt
- **Bildschirmgerechtes Layout** - die Schläger halten Abstand zum Kamerabereich, und auf einem halb aufgeklappten iPhone mit zwei Bildschirmen wird der Falz zum Netz
- **Lokalisierung** - Deutsch, Englisch, Spanisch, Französisch und Italienisch

## Steuerung

| Plattform | Steuerung |
|-----------|-----------|
| macOS | Spieler 1: **W / S** oder **↑ / ↓**, oder mit Maus oder Trackpad ziehen. Spieler 2: **I / K**. **Leertaste** oder **Esc** pausiert. Vollbild lässt sich in den Einstellungen umschalten, und **Beenden** auf dem Startbildschirm schließt das Spiel. |
| iOS / iPadOS | Spieler 1 zieht auf der **rechten Seite**. Im 2-Spieler-Modus zieht Spieler 2 auf der **linken Seite**. |
| tvOS | Auf der Touch-Oberfläche der Siri Remote nach oben und unten wischen, wie auf einem Trackpad. **Play/Pause** pausiert; **Zurück** pausiert, setzt fort und verlässt den Siegerbildschirm. Die Menüs nutzen den Systemfokus und funktionieren daher mit der Fernbedienung und jedem Controller. In den Einstellungen wählen oben und unten eine Einstellung, links und rechts ändern ihren Wert, und Auswählen schaltet sie um. |
| Game-Controller (alle Plattformen) | Linker Stick oder Steuerkreuz bewegen den Schläger; **Menü** (Options beim DualSense) pausiert. Im 2-Spieler-Match spielt der erste Controller rechts und der zweite links. Auf iPhone und iPad lassen sich Touch und Controller mischen. |
| Tastatur am Apple TV | Dieselben Tasten wie am Mac: **W / S** oder **↑ / ↓**, **I / K** für Spieler 2, **Leertaste** zum Pausieren. |

**Spin**: Das Tempo deines Schlägers im Moment des Treffers bestimmt den Spin. Bewegst du ihn beim Schlag nach oben, zieht der Ball nach oben, nach unten entsprechend nach unten; ein ruhiger Schläger spielt den Ball gerade. Der Spin lässt im Flug nach.

**Freie Schlägerbewegung** (Einstellungen → Spiel, standardmäßig aus) ergänzt die Bewegung zur Seite: Richtung Netz ziehen, Stick oder Steuerkreuz nach links und rechts drücken, auf der Siri Remote nach links und rechts wischen oder **A / D** bzw. **← / →** (Spieler 2: **J / L**). Jeder Schläger hält 12 % der Spielfeldbreite vor der Mittellinie an, bzw. vor dem Falz eines halb aufgeklappten iPhones mit zwei Bildschirmen, und kehrt bei jedem Aufschlag zu seiner Grundlinie zurück.

Mit freier Bewegung rückt auch der Computergegner Richtung Netz vor. Wie weit, hängt von Schwierigkeitsgrad und Spielstil ab. Kommt der Ball zurück, bleibt `Leicht` stehen und kann dabei erwischt werden. `Mittel` weicht vor steilen Bällen zurück. `Schwer` berechnet, wo der Ball ankommt, Abpraller an der Bande eingeschlossen, und bleibt nur so weit vorne, wie er ihn von dort noch erreicht. `Defensiv` bleibt eher hinten, `Aggressiv` stürmt ans Netz, und `Spiegelnd` rückt so weit vor wie du.

Auf Mac, iPhone und iPad bedient ein Controller auch alle Bildschirme: Steuerkreuz oder linker Stick bewegen die markierte Auswahl, **A** (Kreuz beim DualSense) aktiviert sie, und **B** (Kreis) geht zurück. In den Einstellungen wählen oben und unten eine Zeile, links und rechts ändern ihren Wert. Die Markierung erscheint nur, solange ein Controller verbunden ist.

## Projektstruktur

Alle Quelltexte der App liegen in `PingPongGame/`; das Xcode-Projekt übernimmt neue Dateien in diesem Ordner automatisch.

**App und Zustand**
- `PongGameApp.swift` - Einstiegspunkt der App; richtet die Audio-Session unter iOS ein
- `ContentView.swift` - Wurzel der App, Ladeablauf, Anzeige der Sheets, automatische Pause, Musik und Tipps
- `GameState.swift` - beobachtbarer Zustand, Matchablauf und Statusmeldungen
- `GameState+Scoring.swift`, `MatchScoring.swift` - Punkte, der Endstand mit wahlweise zwei Punkten Vorsprung und Matchbälle
- `GameState+Endless.swift`, `EndlessRunResult.swift` - Endlos-Läufe und der Rekord
- `GameState+Display.swift`, `GameState+SceneStatus.swift` - abgeleitete Werte für HUD und Overlays und was die Szene zurückmeldet
- `GameState+Announcements.swift`, `GameAnnouncement.swift` - Ansagen für VoiceOver
- `GameState+Progress.swift` - Matchende: Gesamtstatistik, Erfolge und Bestenliste
- `GameState+Persistence.swift`, `GameState+CloudSync.swift` - Speichern und Laden sowie Übernehmen von Änderungen anderer Geräte
- `GameMode.swift`, `Difficulty.swift`, `AIStyle.swift`, `MatchDuration.swift`, `VisualTheme.swift`, `CourtBackground.swift`, `PowerUpType.swift`, `AchievementID.swift`, `WinnerSide.swift`, `GamePhase.swift` - Spieloptionen und Zustände
- `GamePreferences.swift`, `PlayerProgress.swift`, `LifetimeStatistics.swift`, `MatchStatistics.swift`, `LeaderboardEntry.swift` - gespeicherte Einstellungen und Statistik
- `GameConfig.swift`, `RGBColor.swift` - Spielkonstanten und Themenfarben, die sich mischen lassen
- `PlayerProgress+Merge.swift`, `LifetimeStatistics+Merge.swift` - führen Fortschritt von einem anderen Gerät zusammen
- `GameCenterService.swift`, `GameCenterIDs.swift`, `PlayerProgressReporting.swift` - Anmeldung, Erfolge und Bestenlisten in Game Center
- `AppLinks.swift`, `AppVersion.swift` - Adressen der Website und die installierte Version

**Spiel (SpriteKit)**
- `PongScene.swift` - Zustand der Szene und die Update-Schleife pro Frame
- `PongScene+Setup.swift` - Aufbau der Nodes, Themen, Live-Einstellungen und Phasenwechsel
- `PongScene+Gameplay.swift` - Ballbewegung, Computer-KI, Schlägertreffer, Tempoboosts, Banner und Punktwertung
- `PongScene+Serve.swift` - die kurze Pause in der Feldmitte vor jedem Aufschlag
- `PongScene+Spin.swift`, `BallSpin.swift`, `PaddleMotion.swift` - Spin aus der Schlägerbewegung und die Kurve, die er dem Ball gibt
- `PongScene+MatchFinale.swift` - das Matchball-Banner und der Zeitlupen-Zoom auf den entscheidenden Ball
- `PongScene+Endless.swift` - die Wand und die Regeln eines Endlos-Laufs
- `PongScene+BallTrail.swift`, `BallTrailHistory.swift` - verblassende Nachbilder hinter dem Ball
- `PongScene+CourtBackground.swift`, `CourtBackgroundBuilder.swift`, `CourtBackgroundNodes.swift`, `SynthwaveFloor.swift` - die Spielfeld-Hintergründe
- `PongScene+Input.swift` - Touch-Eingabe unter iOS, Tastatur und Maus unter macOS
- `PongScene+Controllers.swift` - Schlägersteuerung per Gamepad und Siri Remote auf allen Plattformen
- `PongScene+ControllerRumble.swift`, `ControllerRumble.swift`, `ControllerRumbleEvent.swift`, `ControllerRumbleTargets.swift` - Vibration der Controller
- `PongScene+Playfield.swift` - der Bereich, in dem Ball und Schläger bleiben; auf dem Mac endet er unter der Werkzeugleiste
- `PongScene+PaddleZone.swift`, `PaddleZone.swift`, `PaddleEdgeInsets.swift` - wie weit sich jeder Schläger Richtung Netz bewegen darf und wie weit seine Grundlinie von der Wand entfernt ist
- `PongScene+TVInput.swift` - Tastatureingabe und Bewegungsbefehle der Fernbedienung auf dem Apple TV
- `PaddleInputMath.swift`, `TouchSurfaceTracker.swift`, `CGVector+Scaling.swift` - Totzone des Sticks, Schlägertempo und trackpadartige Bewegung mit der Fernbedienung
- `PongScene+ReplayPowerUps.swift` - Wiederholung des letzten Punkts und Power-ups
- `PongScene+EffectsAudio.swift` - Partikeleffekte, erzeugte Soundeffekte und Haptik
- `PongScene+ReservedRegions.swift` - Abstand zu Kamera und Falz
- `PaddleCollision.swift` - durchlaufender Test Ball gegen Schläger, damit schnelle Bälle nicht durch einen Schläger rutschen, auch nicht durch einen, der sich auf den Ball zubewegt
- `MirrorAI.swift` - Ziel für den Computerstil „Spiegelnd“: ahmt den Spieler nach und folgt dann dem ankommenden Ball
- `PongScene+ComputerAdvance.swift`, `ComputerAdvance.swift`, `ComputerAdvanceSituation.swift`, `AIApproachReading.swift` - wie weit der Computer bei freier Bewegung Richtung Netz vorrückt
- `BallPrediction.swift`, `BallFlight.swift` - wo der Ball eine Linie kreuzt, Abpraller an der Bande und Spin eingeschlossen

**Audio**
- `BackgroundMusicTrack.swift`, `BackgroundMusicNote.swift`, `BackgroundMusicRenderer.swift`, `MusicNoiseGenerator.swift` - die Noten der Musikschleife und wie daraus Klang wird
- `BackgroundMusicPlayer.swift`, `BackgroundMusicPolicy.swift` - wann die Musik spielt, pausiert oder stoppt
- `WinnerJingle.swift`, `JingleRenderer.swift`, `JingleNote.swift`, `PinkNoiseFilter.swift` - erzeugte Melodien für Sieg, Niederlage und Endlos-Rekord auf dem Siegerbildschirm

**Oberfläche (SwiftUI)**
- `PongGameView.swift` - Host-View für SpriteKit mit Punkteleiste, HUD und Overlays
- `ScoreHeaderView.swift`, `GameHUDView.swift` - Live-Punktestand, Timer, Power-up-Chip und Werkzeugleiste
- `ControlsHint.swift`, `BuiltInControlsHint.swift`, `ControlsHintKind.swift` - der Steuerungshinweis, der Tastatur, Touch oder die verbundenen Controller nennt
- `ModeSelectionOverlay.swift`, `ModeSelectionParts.swift`, `MatchRuleRow.swift`, `GameModeCard.swift`, `GameModeCardBackground.swift`, `StartScreenSmallButtons.swift`, `SmallCardLabel.swift`, `QuitCardButton.swift` - Startbildschirm, mit dem Einstellungen-Knopf und auf dem Mac „Beenden“
- `PauseOverlay.swift`, `PauseEndMatchLabel.swift` - Pausenbildschirm
- `WinnerOverlay.swift`, `WinnerOverlayParts.swift`, `WinnerHeadlineText.swift`, `WinnerMainButtons.swift`, `WinnerMatchHighlights.swift`, `WinnerCapsuleButtonStyle.swift`, `WinnerCapsuleLabel.swift` - Siegerbildschirm
- `OptionsView.swift`, `OptionsSection.swift`, `SettingsToggleRow.swift`, `PowerUpsOptionsCard.swift`, `AudioOptionsCard.swift`, `MusicVolumeRow.swift` - Einstellungs-Sheet
- `StatsView.swift`, `StatsHeaderCard.swift`, `StatsLayout.swift` - Statistik-Sheet
- `AboutView.swift`, `AboutInfoSection.swift`, `AboutLinksSection.swift`, `AboutLinkButtons.swift`, `AboutLinkButton.swift`, `AboutQRCodeTile.swift`, `QRCode.swift` - Info-Sheet, auf dem Apple TV mit QR-Codes statt Links
- `ActiveSheet.swift`, `ActiveSheetContent.swift`, `SheetDoneToolbarItem.swift` - welches Sheet offen ist und seine Fertig-Taste; auf dem Apple TV füllt es den ganzen Bildschirm
- `SheetLayout.swift`, `SheetColumns.swift` - Größen der Sheets und zwei Kartenspalten auf Mac und Apple TV
- `LoadingScreenView.swift` - animierter Startbildschirm mit erzeugtem Jingle
- `ScreenReservations.swift` - reservierte Bildschirmbereiche, die das SwiftUI-Layout mitbenutzt
- `RetroSheetStyle.swift`, `PressScaleButtonStyle.swift`, `PressScaleButtonLabel.swift`, `FullScreenToggleRow.swift`, `GameWindowFullScreen.swift` - gemeinsames Styling und die Vollbild-Einstellung unter macOS
- `InfoChip.swift`, `ChipFlowLayout.swift` - Übersichts-Chips, die in die nächste Zeile rutschen, statt mitten im Wort umzubrechen
- `ValueSlider.swift`, `ValueStepper.swift` - Schieberegler, auf dem Apple TV ohne Schieberegler durch Minus- und Plus-Tasten ersetzt
- `TVRemoteCommands.swift` - was Zurück und Play/Pause auf jedem Bildschirm der Apple-TV-App tun
- `TVOptionsView.swift`, `TVOptionsRow.swift`, `TVOptionsRowLabel.swift`, `TVOptionsRowButtonStyle.swift`, `OptionsGamepadItem+Display.swift` - die Vollbildliste der Einstellungen auf dem Apple TV
- `TVScrollStop.swift`, `TVScreenTitle.swift` - fokussierbare Karten, mit denen Statistik und Info auf dem Apple TV scrollen, und deren Seitentitel
- `HUDButtonLabel.swift` - die Schaltflächen der Werkzeugleiste, mit Neon-Fokusring auf dem Apple TV

**Tipps und Bewertung**
- `OnboardingTips.swift`, `OnboardingTipRules.swift`, `OnboardingEventReporting.swift`, `GameState+Onboarding.swift` - wann welcher Tipp erscheint
- `SpinTip.swift`, `FreeMovementTip.swift`, `PowerUpTip.swift`, `StartScreenTip.swift`, `TVTipViewStyle.swift` - die Tipps
- `ReviewPrompt.swift`, `ReviewRequestModifier.swift` - wann die App um eine Bewertung bittet

**Controller-Menüs und Hinweise**
- `GamepadMenuInput.swift`, `GamepadMenuReader.swift`, `GamepadMenuCommand.swift`, `GamepadMenuEvent.swift` - lesen den Controller auf Mac, iPhone und iPad und machen daraus Menübefehle mit Tastenwiederholung
- `GamepadCommandModifier.swift`, `GamepadTargetModifier.swift`, `GamepadEnvironment.swift`, `GamepadHighlightRing.swift`, `GamepadRing.swift` - geben die Befehle an den vorderen Bildschirm weiter und zeichnen die Auswahlmarkierung
- `MenuNavigation.swift`, `StartScreenTarget.swift`, `PauseMenuTarget.swift`, `WinnerTarget.swift` - wie sich die Auswahl auf jedem Bildschirm bewegt
- `OptionsGamepadItem.swift`, `OptionsGamepadControl.swift`, `View+OptionsGamepadRow.swift` - Einstellungen mit dem Controller ändern
- `ControllerConnectionMonitor.swift`, `ControllerConnectedToast.swift`, `ControllerNotice.swift` - die Meldung „Controller verbunden“

**Ressourcen**
- `Localizable.xcstrings` - alle sichtbaren Texte in fünf Sprachen
- `PrivacyInfo.xcprivacy` - Privacy-Manifest: kein Tracking, keine erhobenen Daten, `UserDefaults` nur für die eigenen Daten der App
- `../PingPongRetro-Info.plist` - Unterstützung für Game-Controller, nur für den Apple-TV-Build

**Außerhalb der App**
- `PingPongRetroTests/` - Unit-Tests
- `docs/` - die Marketing-Website auf GitHub Pages samt Datenschutzseite, die deutschen Seiten in `docs/de/`
- `docs/appstore/` - Texte und Screenshots für den App Store; `docs/GameCenter.md` und `docs/appstore/game-center/` - Einrichtung und Grafiken für Game Center
- `tools/GameCenterArt/` - das Skript, das die Game-Center-Grafiken zeichnet

## Speicherung und iCloud-Abgleich

Einstellungen, Statistik, Erfolge und Einträge der Bestenliste werden lokal in `UserDefaults` gespeichert und in den iCloud-Schlüssel-Wert-Speicher (`NSUbiquitousKeyValueStore`) gespiegelt.

- Das App-Target hat das Entitlement für den iCloud-Schlüssel-Wert-Speicher (`PingPongRetro.entitlements`).
- Beim Start hat die iCloud-Kopie Vorrang, wenn es eine gibt.
- Während die App läuft, werden Änderungen von einem anderen Gerät sofort übernommen: Einstellungen übernehmen die Werte des anderen Geräts, und der Fortschritt wird zusammengeführt (Erfolge vereint, Matches anhand ihrer ID vereint und bei jeder Gesamtzahl der höhere Wert).
- Ohne iCloud-Konto funktioniert alles weiter lokal.

Wer in Game Center angemeldet ist, meldet dort außerdem freigeschaltete Erfolge, den besten Endlos-Lauf und die Zahl der Siege. Ohne Game Center ändert sich im Spiel nichts.

## Datenschutz

Die App erhebt keine personenbezogenen Daten. Sie hat keine Konten, keine Werbung, keine Analyse und kein Tracking und keinen eigenen Netzwerkcode; die einzigen Daten, die das Gerät verlassen, sind der oben beschriebene iCloud-Abgleich und, wenn du Game Center nutzt, deine Erfolge und Bestenlisten-Werte. Die vollständige Erklärung steht in [PRIVACY.de.md](PRIVACY.de.md).

## Voraussetzungen

- Xcode 26.2 oder neuer
- Swift-6-Sprachmodus mit Main-Actor als Standard-Isolation
- macOS 26.2+ / iOS 26.2+ / iPadOS 26.2+ / tvOS 26.2+
- Ein Apple-Entwicklerteam zum Signieren, wegen des iCloud-Entitlements

## Bauen und Testen

Öffne `PingPongRetro.xcodeproj` in Xcode, wähle ein Ziel für macOS, iPhone, iPad oder Apple TV und klick auf **Run**.

- Das Schema `PongGame` startet die App auf Englisch, `PongGameDeutsch` auf Deutsch.
- **⌘U** führt die Unit-Tests in `PingPongRetroTests/` aus. Sie nutzen Swift Testing und decken Matchablauf, Punktwertung mit zwei Punkten Vorsprung und Matchbällen, das Matchball-Finale, Endlos-Läufe, Spin, die Musikschleife, Timer, Statusmeldungen, Erfolge, gespeicherte Daten älterer Versionen, Schlägertreffer und -zonen, Wiederholungen, die Spiegel-KI, die freie Bewegung des Computers und die Ballvorhersage, das Zusammenführen beim iCloud-Abgleich, das Bildschirmlayout, den Steuerungshinweis, Eingaben von Controller und Fernbedienung sowie die Menüsteuerung per Controller ab. Die Tests laufen auf dem Mac und im iPhone- oder iPad-Simulator, aber nicht auf dem Apple TV.
- Der Apple-TV-Simulator reicht einen am Mac angeschlossenen Controller nicht an die App weiter. Teste Controller auf einem echten Apple TV oder auf dem Mac.
- Führe vor jedem Commit `swiftlint` im Projektordner aus. `.swiftlint.yml` beschränkt es auf die Quelltexte von App und Tests; das Projekt hat derzeit keine Warnungen.

## Lizenz

Lizenziert unter der Apache License, Version 2.0. Siehe [LICENSE.md](LICENSE.md).

© 2026 Marcus Deuß
