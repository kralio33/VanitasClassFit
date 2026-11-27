# VanitasClassFit v0.5.0 – Hunter Rotation Preview

Experimentelle Einzelziel-Prognose, keine vollständige oder validierte Kampfsimulation.
Installation: alten Addon-Ordner ersetzen, `/reload`.

## Befehle

| Befehl | Bedeutung |
|---|---|
| `/vcf rotation` | DPS-Aufteilung, Schussanzahl, restliches Mana, erkannte Fähigkeiten |
| `/vcf fight 60` | Simulationsdauer in Sekunden (10–300) |
| `/vcf targetarmor 20` | Angenommene physische Schadensreduktion in Prozent (0–90) |
| `/vcf petuptime 100` | Angenommene Pet-Angriffszeit (0–100 %) |
| `/vcf petextra 0` | Zusätzliche nicht bereits modellierte Pet-Roh-DPS |
| `/vcf dps on` / `/vcf dps off` | DPS-Anzeige ein-/ausschalten |

## Modell

60 Sekunden, voller Manavorrat, konstante Kampf-Mana-Regeneration, 20 % physische Schadensreduktion, 95 % Grundtrefferchance, aktiver Pet 100 % Angriffszeit. Keine Bewegungen. GCD, Castzeit, Abklingzeiten, Auto-Schuss-Verzögerung, Manakosten und anteilige Gift-Ticks werden angenähert. Priorität: Schlangenbiss, Gezielter Schuss, Arkaner Schuss. Keine optimierte Rotation. Bekannte klassische Spell-IDs werden abgefragt; abweichende Forever-IDs können fehlen. Schaden und Kosten orientieren sich an https://forever-codex.com/classes/hunter/; einzelne Rangwerte, AP-Koeffizienten und Pet-Rangwerte sind unbestätigte Annahmen. Unterstützte Talente: Sperrfeuer und Verbesserter Arkaner Schuss, sofern erkannt. Live-Fernkampfschaden und Pet-Nahkampfschaden dienen als Basis; gearbedingte Änderungen an Waffen-DPS, Tempo der Waffe, AP, Beweglichkeit, Intelligenz, MP5 und erkannten passiven Setboni werden angenähert. Krit und Trefferchance aus aktuellen API-Werten bleiben beim Itemtausch konstant; Rating- und Attributkonversionen dafür fehlen. Pet-Autoangriff und erkannte aktive Autocast-Ränge von Beißen/Klaue mit gemeinsamem Fokusbudget (angenommen 5/s) werden modelliert. Pet-AP-Skalierung mit Spieler-Gear, Pet-Krit/Treffer, temporäre Buffs, Procs, weitere Fähigkeiten (inkl. Falke), Nahkampfrotation und komplexe Setboni fehlen. Pet-Zusatz-DPS nur für nicht bereits enthaltene Effekte verwenden. Die alte Roh-DPS-Anzeige bleibt getrennt erhalten.

## Tests
Lua-Syntax beider Dateien und isoliertes Rotationsmodell: Upgrade, null Mana, Pet-Uptime null, Summe der Komponenten. Kein Test im Forever-Client. Die bestehende Talenterkennung wurde nicht geändert.
