# 🌸 Tomatess

Ein Fallende-Blöcke-Puzzlespiel mit Kirschblüten-Explosionen.

- Jede volle Reihe explodiert und sprengt umliegende Blöcke weg – vier Reihen auf einmal machen den großen **BOOM** mit Kirschblütenregen.
- Levelsystem bis **Level 20** (alle 2000 Punkte), bei jedem Level-Up einen Stein aufwerten (+3 % pro Stufe, bis Stufe 5).
- Ab **Level 10** einen Stein für den Rest des Spiels verbannen.
- Musik zum Durchschalten: 90er Synth, Rock und Metal – mit eigenen Lautstärkereglern für Ton und Musik.
- Bestenliste, Vorschau auf den nächsten Stein, Touch-Steuerung und responsives Layout für Handy, Tablet und PC.

## Steuerung

| Taste | Aktion |
|---|---|
| ← → | bewegen |
| ↑ / X | drehen (Z zurück) |
| ↓ | schneller fallen |
| Leertaste | sofort fallen lassen |
| P | Pause |

## Projektaufbau

| Pfad | Inhalt |
|---|---|
| `blockbeben/index.html` | das komplette Spiel (eine Datei, im Browser spielbar) |
| `blockbeben/electron/` | Windows-App mit Electron und automatischen Updates über [Velopack](https://velopack.io) → `npm install`, dann `npm run dist` (braucht das .NET-Tool `vpk`) baut `Releases/Tomatess-win-Setup.exe` |
| `blockbeben/desktop/` | kleiner Installer (~70 KB), öffnet das Spiel als Edge-App → `build.ps1` |
| `blockbeben/logo/` | Kirschblüten-Logo und Icon |
| `blockbeben/set-version.ps1` | erhöht die Versionsnummer überall (`-Part patch/minor/major`) |

## Download

**[Tomatess-win-Setup.exe herunterladen](https://github.com/tomalf1985/tomatess/releases/latest/download/Tomatess-win-Setup.exe)**: einmal installieren, danach aktualisiert sich Tomatess von selbst. Alle Versionen gibt es unter **[Releases](https://github.com/tomalf1985/tomatess/releases)**.

Die Installer liegen nicht im Repository (zu groß), sondern werden von der GitHub Action `.github/workflows/release.yml` gebaut: Sobald ein Versions-Tag wie `v1.2.0` gepusht wird, baut sie die App auf Windows, packt sie mit Velopack (inklusive kleinem Delta-Update zur Vorversion) und veröffentlicht alles als neues Release. Installierte Apps finden das Update beim nächsten Start.
