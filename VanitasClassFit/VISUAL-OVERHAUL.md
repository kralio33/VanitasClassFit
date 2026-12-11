# VanitasClassFit 2.0.0-alpha.2 — Visual Overhaul

Basis: vollständiges Installationsarchiv 2.0.0-alpha.1. Interface 16001.

## Bedienung

- `/vcf ui` oder `/vcf design`: Design-Einstellungen. Auch über Minimap → UI-Design einstellen.
- `/vcf party on`: erweiterte Gruppenanzeige aktivieren, falls bisher deaktiviert.
- `/vcf party demo`: Gruppen- und Loot-Vorschau ohne Gruppe. Beispieldaten.
- `/vcf party`: bestehende Gruppenoptionen (Position, XP, Porträts, Buffs, Cast, Pet, Ziel, Datenaustausch, Loot).
- Tooltip-Vorschau: Maus über die Schaltfläche im Designfenster halten. Fiktives Item und Beispielwerte.
- SHIFT am echten Item-Tooltip: Details (bisherige Detailansicht bleibt erhalten).

## Änderungen

- Gemeinsame Farbpaletten Vanitas Dark, Modern Flat und Classic Fantasy, standardmäßig Vanitas Dark.
- Flache Gruppenframes mit Klassenfarben (optional grüne HP-Balken), klaren Hintergrundflächen, schmalen Rahmen, Ressourcen- und XP-Balken. Kompaktmodus berücksichtigt deaktivierte XP-Anzeige.
- 2D-Porträt/Klassenicon bleibt erhalten; optionales 3D-PlayerModel mit Rückfall bei fehlender API bzw. Fehler. Standard: 2D. Vorschau nutzt Klassenicons.
- Ziel- und Aggro-Hervorhebung (nur vom Client gelieferte Threat-Werte), Offline/Tod/Reichweite. Buff-/Debuff-Rahmen; Debuffs rot, keine garantierte Dispel-Erkennung.
- Horizontale Anordnung mit Umbruch anhand der UI-Breite. Loot-Info steht dann unter dem Mitglied; bei vertikaler Anordnung rechts. Bei horizontaler Anordnung und aktiviertem Loot-Modul wird Platz für Loot reserviert, um Karten im Kampf nicht umzupositionieren.
- Dynamische Loot-Info mit Fit-Balken. Originale Roll-Entscheidungen, Unbekannt-Zustände, Warnungen und Vergleichsdaten bleiben erhalten.
- Eigener Fit-Score zuerst, grafischer Ring und Fit-Balken mit exakten Zahlen /100, Klassenicons, farbige Abschnittsüberschriften. Die Texturen sind in 5-Punkte-Stufen gerendert; der Zahlenwert bleibt exakt auf ganze Punkte gerundet. Die Original-Itemdaten und Blizzard-Tooltip-Anker bleiben erhalten.
- Ausrüstungsänderungen weiterhin in Modellpunkten und ggf. DPS, nicht in irreführenden Prozenten. Fit ist keine Upgrade-Wahrscheinlichkeit. Datenqualität wird weiterhin angezeigt. Keine Änderung der Bewertungslogik.
- Modernen Tooltip und grafische Skalen separat deaktivierbar. Design-Reset betrifft ausschließlich visuelle Optionen. Gruppen-Skalierung und Hintergrunddeckkraft separat einstellbar. Deckkraft betrifft VCF-Gruppenflächen und VCF-Einstellungsfenster, nicht den Blizzard-Tooltip.
- Gespeicherte Einstellungen bleiben kompatibel; neue Optionen in `VanitasClassFitDB.visual`. Änderungen an sicheren Gruppenlayouts nur außerhalb des Kampfes.

## Prüfungen

- Lua 5.4: alle Lua-Dateien syntaktisch geladen.
- Originale `Tools/test.lua`: 53 explizite Prüfungen und 500 synthetische Ranking-Fälle bestanden.
- `Tools/test_ui.lua`: 37 zusätzliche Prüfungen im simulierten Client (Theme, Tooltip, Layout, XP, horizontale Anordnung, Modell-Fallback, Loot-Sichtbarkeit, Kampf-Sperre, Settings).
- ZIP-Integrität und referenzierte Grafikdateien geprüft.

Die Offline-Prüfungen ersetzen keinen Test im echten WoW-Forever-Client. Schriftgrößen, tatsächliche Textur-/Modellwiedergabe, Kampfverhalten und Addon-Kompatibilität sollten im Spiel geprüft werden. Der Native-Tooltip wird nicht vollständig durch ein eigenes Fenster ersetzt. Die Engine liefert nur die vom Client zugänglichen Daten, insbesondere keine frei verfügbaren XP oder Talentinformationen anderer Spieler. Keine GitHub-/CurseForge-Veröffentlichung.
