# PingPong Retro

[English](README.md) · **Deutsch**

Ein Arcade-Tischtennisspiel im Retro-Stil, gebaut mit SwiftUI, SpriteKit und AVFoundation für **macOS**, **iPhone**, **iPad** und **Apple TV**.

**Website:** [marcus1068.github.io/PongGame/de](https://marcus1068.github.io/PongGame/de/) · **Datenschutz:** [PRIVACY.de.md](PRIVACY.de.md)

![Startbildschirm von PingPong Retro](docs/images/de/start-screen.png)

![PingPong Retro auf dem Apple TV, beide Schläger Richtung Netz vorgerückt](docs/images/de/apple-tv.png)

## Funktionen

- **1-Spieler- und 2-Spieler-Modus** - gegen den Computer oder lokal mit einem zweiten Spieler
- **Schwierigkeitsgrade und Spielstile der KI** - stell den Gegner mit `Leicht`, `Mittel` oder `Schwer` und den Stilen `Ausgewogen`, `Defensiv`, `Aggressiv` oder `Spiegelnd` ein
- **Eigene Matchregeln** - Zielpunktzahl, Zeitmatches mit Verlängerung, in der der nächste Punkt entscheidet, und wahlweise Tempoboosts im Ballwechsel
- **Power-ups** - sammle in langen Ballwechseln `Paddle-Boost`, `Langsamer Ball` und `Kurvenschuss`
- **Wiederholung** - spiel den letzten Punkt aus einem Highlight-Puffer im Speicher noch einmal ab
- **Fortschritt** - Gesamtstatistik, Erfolge und eine lokale Bestenliste, per iCloud auf allen Geräten abgeglichen
- **Ton und Haptik** - Soundeffekte ein- und ausschalten, Lautstärke regeln und Haptik aktivieren. Alle Töne werden im Code erzeugt; auf iPhone und iPad mischen sie sich mit laufender Musik und bleiben im Stummmodus still
- **Retro-Look** - wähle zwischen den Themen `Synthwave`, `Retro-Grün-CRT`, `Bernsteinmonitor` und `Minimal Monochrom` mit passenden Spielfarben, Partikeleffekten und Arcade-Präsentation
- **Freie Schlägerbewegung** - eine optionale Einstellung, mit der sich die Schläger auch Richtung Netz bewegen, mit sicherem Abstand zur Mittellinie; per Touch, Maus, Tastatur, Fernbedienung oder Controller. Der Computer rückt dann ebenfalls vor
- **Game-Controller** - spiel mit einem Gamepad wie dem PlayStation DualSense oder einem Xbox-Controller auf Apple TV, Mac, iPhone und iPad, auch in den Menüs; eine kurze Meldung nennt jeden Controller, sobald er verbunden ist
- **Pause und Match beenden** - der Pausenbildschirm bietet „Fortsetzen“ und „Match beenden“, womit du ein Match vorzeitig verlässt, ohne dass ein Ergebnis gespeichert wird
- **Für Apple TV gemacht** - Einstellungen, Statistik und Info öffnen sich im Vollbild und lassen sich mit Fernbedienung oder Controller durchblättern, ausgewählte Schaltflächen bekommen einen Neonring, und der Punktestand steht groß oben, gut lesbar vom Sofa aus
- **Automatische Pause** - ein laufendes Match pausiert, wenn die App in den Hintergrund geht oder auf dem Mac eine andere App in den Vordergrund kommt
- **Bildschirmgerechtes Layout** - die Schläger halten Abstand zum Kamerabereich, und auf einem halb aufgeklappten iPhone mit zwei Bildschirmen wird der Falz zum Netz
- **Lokalisierung** - Deutsch, Englisch, Spanisch, Französisch und Italienisch

## Steuerung

| Plattform | Steuerung |
|-----------|-----------|
| macOS | Spieler 1: **W / S** oder **↑ / ↓**, oder mit Maus oder Trackpad ziehen. Spieler 2: **I / K**. **Leertaste** oder **Esc** pausiert. Vollbild lässt sich in den Einstellungen umschalten. |
| iOS / iPadOS | Spieler 1 zieht auf der **rechten Seite**. Im 2-Spieler-Modus zieht Spieler 2 auf der **linken Seite**. |
| tvOS | Auf der Touch-Oberfläche der Siri Remote nach oben und unten wischen, wie auf einem Trackpad. **Play/Pause** pausiert; **Zurück** pausiert, setzt fort und verlässt den Siegerbildschirm. Die Menüs nutzen den Systemfokus und funktionieren daher mit der Fernbedienung und jedem Controller. In den Einstellungen wählen oben und unten eine Einstellung, links und rechts ändern ihren Wert, und Auswählen schaltet sie um. |
| Game-Controller (alle Plattformen) | Linker Stick oder Steuerkreuz bewegen den Schläger; **Menü** (Options beim DualSense) pausiert. Im 2-Spieler-Match spielt der erste Controller rechts und der zweite links. Auf iPhone und iPad lassen sich Touch und Controller mischen. |
| Tastatur am Apple TV | Dieselben Tasten wie am Mac: **W / S** oder **↑ / ↓**, **I / K** für Spieler 2, **Leertaste** zum Pausieren. |

**Freie Schlägerbewegung** (Einstellungen → Spiel, standardmäßig aus) ergänzt die Bewegung zur Seite: Richtung Netz ziehen, Stick oder Steuerkreuz nach links und rechts drücken, auf der Siri Remote nach links und rechts wischen oder **A / D** bzw. **← / →** (Spieler 2: **J / L**). Jeder Schläger hält 12 % der Spielfeldbreite vor der Mittellinie an, bzw. vor dem Falz eines halb aufgeklappten iPhones mit zwei Bildschirmen, und kehrt bei jedem Aufschlag zu seiner Grundlinie zurück.

Mit freier Bewegung rückt auch der Computergegner Richtung Netz vor. Wie weit, hängt von Schwierigkeitsgrad und Spielstil ab. Kommt der Ball zurück, bleibt `Leicht` stehen und kann dabei erwischt werden. `Mittel` weicht vor steilen Bällen zurück. `Schwer` berechnet, wo der Ball ankommt, Abpraller an der Bande eingeschlossen, und bleibt nur so weit vorne, wie er ihn von dort noch erreicht. `Defensiv` bleibt eher hinten, `Aggressiv` stürmt ans Netz, und `Spiegelnd` rückt so weit vor wie du.

Auf Mac, iPhone und iPad bedient ein Controller auch alle Bildschirme: Steuerkreuz oder linker Stick bewegen die markierte Auswahl, **A** (Kreuz beim DualSense) aktiviert sie, und **B** (Kreis) geht zurück. In den Einstellungen wählen oben und unten eine Zeile, links und rechts ändern ihren Wert. Die Markierung erscheint nur, solange ein Controller verbunden ist.

## Projektstruktur

Alle Quelltexte der App liegen in `PingPongGame/`; das Xcode-Projekt übernimmt neue Dateien in diesem Ordner automatisch.

**App und Zustand**
- `PongGameApp.swift` - Einstiegspunkt der App; richtet die Audio-Session unter iOS ein
- `ContentView.swift` - Wurzel der App, Ladeablauf, Anzeige der Sheets und automatische Pause
- `GameState.swift` - beobachtbarer Zustand, Matchablauf und Statusmeldungen
- `GameState+Display.swift` - abgeleitete Werte für HUD und Overlays, etwa der formatierte Timer
- `GameState+Progress.swift` - Matchende: Gesamtstatistik, Erfolge und Bestenliste
- `GameState+Persistence.swift`, `GameState+CloudSync.swift` - Speichern und Laden sowie Übernehmen von Änderungen anderer Geräte
- `GameMode.swift`, `Difficulty.swift`, `AIStyle.swift`, `MatchDuration.swift`, `VisualTheme.swift`, `PowerUpType.swift`, `AchievementID.swift`, `WinnerSide.swift`, `GamePhase.swift` - Spieloptionen und Zustände
- `GamePreferences.swift`, `PlayerProgress.swift`, `LifetimeStatistics.swift`, `MatchStatistics.swift`, `LeaderboardEntry.swift` - gespeicherte Einstellungen und Statistik
- `GameConfig.swift` - Spielkonstanten
- `PlayerProgress+Merge.swift`, `LifetimeStatistics+Merge.swift` - führen Fortschritt von einem anderen Gerät zusammen

**Spiel (SpriteKit)**
- `PongScene.swift` - Zustand der Szene und die Update-Schleife pro Frame
- `PongScene+Setup.swift` - Aufbau der Nodes, Themen, Live-Einstellungen und Phasenwechsel
- `PongScene+Gameplay.swift` - Ballbewegung, Computer-KI, Schlägertreffer, Tempoboosts und Punktwertung
- `PongScene+Input.swift` - Touch-Eingabe unter iOS, Tastatur und Maus unter macOS
- `PongScene+Controllers.swift` - Schlägersteuerung per Gamepad und Siri Remote auf allen Plattformen
- `PongScene+PaddleZone.swift`, `PaddleZone.swift` - wie weit sich jeder Schläger Richtung Netz bewegen darf
- `PongScene+TVInput.swift` - Tastatureingabe und Bewegungsbefehle der Fernbedienung auf dem Apple TV
- `PaddleInputMath.swift`, `TouchSurfaceTracker.swift` - Totzone des Sticks, Schlägertempo und trackpadartige Bewegung mit der Fernbedienung
- `PongScene+ReplayPowerUps.swift` - Wiederholung des letzten Punkts und Power-ups
- `PongScene+EffectsAudio.swift` - Partikeleffekte, erzeugte Soundeffekte und Haptik
- `PongScene+ReservedRegions.swift` - Abstand zu Kamera und Falz
- `PaddleCollision.swift` - durchlaufender Test Ball gegen Schläger, damit schnelle Bälle nicht durch einen Schläger rutschen, auch nicht durch einen, der sich auf den Ball zubewegt
- `MirrorAI.swift` - Ziel für den Computerstil „Spiegelnd“: ahmt den Spieler nach und folgt dann dem ankommenden Ball
- `PongScene+ComputerAdvance.swift`, `ComputerAdvance.swift`, `ComputerAdvanceSituation.swift`, `AIApproachReading.swift` - wie weit der Computer bei freier Bewegung Richtung Netz vorrückt
- `BallPrediction.swift` - wo der Ball eine Linie kreuzt, Abpraller an der Bande eingeschlossen

**Oberfläche (SwiftUI)**
- `PongGameView.swift` - Host-View für SpriteKit mit Punkteleiste, HUD und Overlays
- `ScoreHeaderView.swift`, `GameHUDView.swift` - Live-Punktestand, Timer, Power-up-Chip und Werkzeugleiste
- `ModeSelectionOverlay.swift`, `ModeSelectionParts.swift`, `GameModeCard.swift` - Startbildschirm
- `PauseOverlay.swift`, `PauseEndMatchLabel.swift`, `WinnerOverlay.swift`, `WinnerOverlayParts.swift`, `WinnerCapsuleButtonStyle.swift` - Pausen- und Siegerbildschirm
- `WinnerJingle.swift`, `JingleRenderer.swift` - erzeugte Melodien für Sieg, Niederlage und Endlos-Rekord auf dem Siegerbildschirm
- `OptionsView.swift`, `OptionsSection.swift`, `SettingsToggleRow.swift`, `PowerUpsOptionsCard.swift` - Einstellungs-Sheet
- `StatsView.swift`, `AboutView.swift` - Sheets für Statistik und Info
- `ActiveSheet.swift`, `ActiveSheetContent.swift` - welches Sheet offen ist; auf dem Apple TV füllt es den ganzen Bildschirm
- `LoadingScreenView.swift` - animierter Startbildschirm mit erzeugtem Jingle
- `ScreenReservations.swift` - reservierte Bildschirmbereiche, die das SwiftUI-Layout mitbenutzt
- `RetroSheetStyle.swift`, `PressScaleButtonStyle.swift`, `FullScreenToggleRow.swift` - gemeinsames Styling und die Vollbild-Einstellung unter macOS
- `InfoChip.swift`, `ChipFlowLayout.swift` - Übersichts-Chips, die in die nächste Zeile rutschen, statt mitten im Wort umzubrechen
- `ValueSlider.swift`, `ValueStepper.swift` - Schieberegler, auf dem Apple TV ohne Schieberegler durch Minus- und Plus-Tasten ersetzt
- `TVRemoteCommands.swift` - was Zurück und Play/Pause auf jedem Bildschirm der Apple-TV-App tun
- `TVOptionsView.swift`, `TVOptionsRow.swift`, `TVOptionsRowLabel.swift`, `TVOptionsRowButtonStyle.swift`, `OptionsGamepadItem+Display.swift` - die Vollbildliste der Einstellungen auf dem Apple TV
- `TVScrollStop.swift`, `TVScreenTitle.swift` - fokussierbare Karten, mit denen Statistik und Info auf dem Apple TV scrollen, und deren Seitentitel
- `SettingsCapsuleLabel.swift`, `HUDButtonLabel.swift` - die Schaltflächen für Einstellungen und Werkzeugleiste, mit Neon-Fokusring auf dem Apple TV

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

## Speicherung und iCloud-Abgleich

Einstellungen, Statistik, Erfolge und Einträge der Bestenliste werden lokal in `UserDefaults` gespeichert und in den iCloud-Schlüssel-Wert-Speicher (`NSUbiquitousKeyValueStore`) gespiegelt.

- Das App-Target hat das Entitlement für den iCloud-Schlüssel-Wert-Speicher (`PingPongRetro.entitlements`).
- Beim Start hat die iCloud-Kopie Vorrang, wenn es eine gibt.
- Während die App läuft, werden Änderungen von einem anderen Gerät sofort übernommen: Einstellungen übernehmen die Werte des anderen Geräts, und der Fortschritt wird zusammengeführt (Erfolge vereint, Matches anhand ihrer ID vereint und bei jeder Gesamtzahl der höhere Wert).
- Ohne iCloud-Konto funktioniert alles weiter lokal.

## Datenschutz

Die App erhebt keine personenbezogenen Daten. Sie hat keine Konten, keine Werbung, keine Analyse und kein Tracking und keinen eigenen Netzwerkcode; die einzigen Daten, die das Gerät verlassen, sind der oben beschriebene iCloud-Abgleich. Die vollständige Erklärung steht in [PRIVACY.de.md](PRIVACY.de.md).

## Voraussetzungen

- Xcode 26.2 oder neuer
- Swift-6-Sprachmodus mit Main-Actor als Standard-Isolation
- macOS 26.2+ / iOS 26.2+ / iPadOS 26.2+ / tvOS 26.2+
- Ein Apple-Entwicklerteam zum Signieren, wegen des iCloud-Entitlements

## Bauen und Testen

Öffne `PingPongRetro.xcodeproj` in Xcode, wähle ein Ziel für macOS, iPhone, iPad oder Apple TV und klick auf **Run**.

- Das Schema `PongGame` startet die App auf Englisch, `PongGameDeutsch` auf Deutsch.
- **⌘U** führt die Unit-Tests in `PingPongRetroTests/` aus. Sie nutzen Swift Testing und decken Matchablauf, Punktwertung, Timer, Statusmeldungen, Erfolge, gespeicherte Daten älterer Versionen, Schlägertreffer und -zonen, Wiederholungen, die Spiegel-KI, die freie Bewegung des Computers und die Ballvorhersage, das Zusammenführen beim iCloud-Abgleich, das Bildschirmlayout, Eingaben von Controller und Fernbedienung sowie die Menüsteuerung per Controller ab. Das Test-Target läuft unter iOS, wähle zum Ausführen also einen iPhone- oder iPad-Simulator.
- Der Apple-TV-Simulator reicht einen am Mac angeschlossenen Controller nicht an die App weiter. Teste Controller auf einem echten Apple TV oder auf dem Mac.
- Führe vor jedem Commit `swiftlint` im Projektordner aus. `.swiftlint.yml` beschränkt es auf die Quelltexte von App und Tests; das Projekt hat derzeit keine Warnungen.

## Lizenz

Lizenziert unter der Apache License, Version 2.0. Siehe [LICENSE.md](LICENSE.md).

© 2026 Marcus Deuß
