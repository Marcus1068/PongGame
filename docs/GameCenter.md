# Game Center einrichten

PingPong Retro meldet Erfolge und zwei Bestenlisten an Game Center. Die App
kennt die Kennungen schon (`PingPongGame/GameCenterIDs.swift`). Damit Game
Center sie annimmt, müssen sie einmal in App Store Connect angelegt werden.
Solange das fehlt, läuft das Spiel normal weiter. Game Center lehnt die
Meldungen dann nur ab, und die App versucht es beim nächsten Start erneut.

## 1. Game Center für die App einschalten

1. App Store Connect → Apps → **PingPong Retro**.
2. Für jede Plattform (iOS, macOS, tvOS) die Version öffnen, die gerade
   vorbereitet wird.
3. Im Abschnitt **Game Center** das Häkchen setzen.
4. Unter **Features → Game Center** die Gruppen anlegen, wie unten
   beschrieben. Erfolge und Bestenlisten gelten für alle Plattformen der
   App, wenn die App eine gemeinsame App-ID für alle drei nutzt (bei
   PingPong Retro ist das der Fall).

Im Projekt ist bereits eingetragen:

- Entitlement `com.apple.developer.game-center` in `PingPongRetro.entitlements`
- Für den Mac `ENABLE_OUTGOING_NETWORK_CONNECTIONS = YES`, weil die
  Sandbox sonst die Verbindung zu Game Center blockiert

Beim nächsten Archivieren erneuert Xcode die Provisioning-Profile
automatisch mit der Game-Center-Berechtigung.

## 2. Erfolge (Achievements)

Typ: normaler Erfolg, **nicht** versteckt, **nicht** mehrfach erreichbar.
Für jeden Erfolg braucht App Store Connect ein Bild mit 512 × 512 oder
1024 × 1024 Pixeln (PNG oder JPEG, ohne Transparenz) und eine Punktzahl.
Insgesamt sind höchstens 1000 Punkte erlaubt. Die fertigen Bilder liegen in
[`appstore/game-center`](appstore/game-center) (1024 × 1024, PNG).

| Referenzname | Kennung (ID) | Punkte | Bild |
|---|---|---|---|
| Erster Sieg | `pingpongretro.achievement.firstVictory` | 10 | `achievement-firstVictory.png` |
| Ballwechsel-Meister | `pingpongretro.achievement.rallyMaster` | 20 | `achievement-rallyMaster.png` |
| Tempojunkie | `pingpongretro.achievement.speedJunkie` | 20 | `achievement-speedJunkie.png` |
| Taktiker | `pingpongretro.achievement.tactician` | 30 | `achievement-tactician.png` |
| Marathon-Match | `pingpongretro.achievement.marathon` | 30 | `achievement-marathon.png` |
| Sammler | `pingpongretro.achievement.collector` | 40 | `achievement-collector.png` |

Die Texte entsprechen denen in der App. „Vor dem Erreichen“ und „Nach dem
Erreichen“ dürfen gleich sein.

| Kennung | Deutsch: Titel / Beschreibung | Englisch: Title / Description |
|---|---|---|
| …firstVictory | Erster Sieg / Gewinne dein erstes Match. | First Victory / Win your first match. |
| …rallyMaster | Ballwechsel-Meister / Erreiche einen Ballwechsel mit 12 Treffern. | Rally Master / Reach a 12-hit rally. |
| …speedJunkie | Tempojunkie / Löse drei Tempoboosts in einem Match aus. | Speed Junkie / Trigger three speed boosts in one match. |
| …tactician | Taktiker / Gewinne mit deaktivierten Power-ups. | Tactician / Win with power-ups disabled. |
| …marathon | Marathon-Match / Beende ein Zeitmatch, das in die Verlängerung geht. | Marathon Match / Finish a timed match that reaches overtime. |
| …collector | Sammler / Sammle alle Power-up-Typen ein. | Collector / Collect all power-up types. |

Wer die App auch auf Spanisch, Französisch oder Italienisch anbietet, kann
die Texte aus `Localizable.xcstrings` übernehmen. Fehlt eine Sprache, zeigt
Game Center die englische Fassung.

## 3. Bestenlisten (Leaderboards)

Typ: **klassisch**, Wertung **Bestwert**, Sortierung **absteigend**
(höchster Wert oben), Format **Ganzzahl**. Ein Bild ist optional; passende
Bilder liegen ebenfalls in [`appstore/game-center`](appstore/game-center):
`leaderboard-endless.png` und `leaderboard-wins.png`.

| Referenzname | Kennung (ID) | Deutsch | Englisch | Einheit (de / en) |
|---|---|---|---|---|
| Endlos-Rekord | `pingpongretro.leaderboard.endless` | Endlos-Rekord | Endless Record | Treffer / returns |
| Siege gegen den Computer | `pingpongretro.leaderboard.wins` | Siege gegen den Computer | Wins vs Computer | Siege / wins |

Die App meldet den Endlos-Rekord und die Gesamtzahl der Siege gegen den
Computer. Matches zu zweit zählen nicht, damit niemand die Liste mit
Spielen gegen sich selbst füllen kann.

## 4. Testen

1. In App Store Connect müssen Erfolge und Bestenlisten angelegt sein, bevor
   die App sie annimmt. Freigegeben müssen sie erst mit der ersten Version,
   die Game Center nutzt.
2. Auf einem Testgerät in **Einstellungen → Game Center** mit der eigenen
   Apple-ID anmelden. Entwicklungs- und TestFlight-Builds landen
   automatisch in einer getrennten Testumgebung.
3. App starten: Oben erscheint kurz der Game-Center-Willkommensgruß.
4. Unter **Statistik** führt die Schaltfläche **Game Center** zur Übersicht
   mit Erfolgen und Bestenlisten.

Die App meldet beim Start alles, was der gespeicherte Fortschritt schon
enthält. Bereits verdiente Erfolge erscheinen deshalb sofort in Game Center.

## 5. Bilder ändern

Die Bilder entstehen mit `tools/GameCenterArt/main.swift`. Motive und Farben
stehen dort als Pixelraster. Nach einer Änderung erzeugt dieser Aufruf alle
Bilder neu (aus dem Hauptordner des Repos):

```sh
swiftc -O -o /tmp/gcart tools/GameCenterArt/main.swift
/tmp/gcart docs/appstore/game-center /tmp/game-center-overview.png
```
