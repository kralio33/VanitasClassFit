# Loot Inspector – VCF 0.8.0

Live-Analyse von Gruppen-Beutewürfen in **WoW Forever 1.60.1**. Das Addon trifft keine Würfelentscheidung für dich und sendet keine automatischen Chatnachrichten.

## Bedienung

- Bei einem Gruppendrop zeigt VCF ein verschiebbares Fenster über dem nativen Würfelfenster, sofern der Client diese Position bereitstellt.
- Für jeden Spieler werden Name, Klasse, bekannte Entscheidung (Bedarf/Gier/Passen), Würfelzahl und gegebenenfalls Gewinnerstatus angezeigt.
- Bei **Bedarf** berechnet VCF eine **heuristische Klasseneignung** (0–100), *keine Verbesserung gegenüber der Ausrüstung des anderen Spielers*. Niedrige Werte werden dezent markiert. Nicht tragbare Gegenstände erscheinen entsprechend.
- Tooltip über der Anzeige: kurze Begründung zur Item-Eignung.
- Das Addon zeigt maximal drei Drops gleichzeitig an. Weitere werden gezählt.
- Nach Abschluss bleibt der Wurf kurz sichtbar. Ein lokaler Verlauf kann die letzten 30 abgeschlossenen Würfe speichern.

## Befehle

| Befehl | Wirkung |
| --- | --- |
| `/vcf loottest` | Testansicht mit vier simulierten Würflern an/aus |
| `/vcf lootinspect history` | Lokal gespeicherte Lootentscheidungen anzeigen |
| `/vcf lootinspect on` | Inspector aktivieren |
| `/vcf lootinspect off` | Inspector deaktivieren |
| `/vcf lootinspect scale 0.85` | Skalierung (0,65–1,5; Dezimalpunkt) |
| `/vcf lootinspect threshold 40` | Warnschwelle für Klasseneignung (1–79) |
| `/vcf` | Einstellungen einschließlich Inspector-Schaltern |

Das Fenster lässt sich mit der **linken Maustaste am Hintergrund verschieben**; die Position wird gespeichert. Die Schließen-Schaltfläche deaktiviert die Anzeige, bis du sie wieder einschaltest.

## Datenquellen & Kompatibilität

Forever 1.60.1: `C_LootHistory.GetSortedDropsForEncounter`, `C_LootHistory.GetSortedInfoForDrop`, `rollInfos`, `LOOT_HISTORY_UPDATE_DROP`.

Ein älterer `C_LootHistory.GetItem/GetPlayerInfo`-Adapter ist als Fallback vorhanden. Daten, die der Spielclient nicht herausgibt, erscheinen als **unbekannt**. Es ist nicht erforderlich, dass alle Gruppenmitglieder VCF installiert haben, wenn die LootHistory-API deren Würfelentscheidungen liefert.

Die Klasseneignung verwendet die bestehende VCF-Klassen-, Waffen- und Attributengine. Sie kann persönliche Lootabsichten, Off-Spec, Gruppenregeln, Setboni des anderen Spielers und echte Upgrades **nicht** beurteilen. Es gibt keine automatische Ninja-Looter-Kennzeichnung.

## Einschränkungen / Ingame-Test

- Provisorischer Positionierungs-Fallback, wenn der Forever-Client keine bekannte Gruppenloot-Frame-Referenz liefert.
- Nicht im echten WoW-Forever-Gruppenloot getestet. Besonders Event-Lieferung, UI-Position und Frame-Taint müssen im Client geprüft werden.
- Keine Übertragung von Ausrüstung oder Spezialisierung zwischen VCF-Nutzern und keine Synchronisierung mit VanitasGuildCalendar in dieser Version.
- Keine automatischen Entscheidungen und keine Loot-Verteilung.

## Entwicklertests

```bash
lua5.1 Tools/test_weapon_fit.lua
lua5.1 Tools/test_ui_cache.lua
lua5.1 Tools/test_loot_inspector.lua
find VanitasClassFit -name '*.lua' -print0 | xargs -0 -n1 luac5.1 -p
```
