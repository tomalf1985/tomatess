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
| `blockbeben/electron/` | Windows-App mit Electron → `npm install`, dann `npm run dist` baut `dist/Tomatess-Setup-<version>.exe` |
| `blockbeben/desktop/` | kleiner Installer (~70 KB), öffnet das Spiel als Edge-App → `build.ps1` |
| `blockbeben/logo/` | Kirschblüten-Logo und Icon |
| `blockbeben/set-version.ps1` | erhöht die Versionsnummer überall (`-Part patch/minor/major`) |

Die fertigen Installer liegen nicht im Repository (zu groß), sie werden mit den Skripten oben gebaut.
