# VanitasClassFit 2.0.0-alpha.1 – Intelligence Update

Lokaler Testbuild auf Grundlage von 1.0.0-beta.1, Interface 16001. Keine Veröffentlichung und kein Git-Push.

## Installation
WoW beenden, bisherigen VanitasClassFit-Ordner sichern und ersetzen. Den Ordner VanitasClassFit aus dem ZIP direkt in Interface/AddOns kopieren. SavedVariables nicht löschen. Separates VanitasPartyFrames deaktivieren. Keine externe Laufzeit nötig.

## Bedienung
- `/vcf` – Einstellungen, einschließlich Spielprofil
- `/vcf mode auto|leveling|dungeon|raid|farm|pvp` – Auto verwendet unter Stufe 60 Leveling, ab 60 Raid. Die Raid-Annahmen gelten nicht für jeden Gegner.
- `/vcf profile` – Talentprofile anzeigen; `/vcf profile 1` bis `4` manuell auswählen (4 nur Druide); `/vcf auto` – Talenterkennung
- `/vcf hitcap auto|off|8` – Szenario-Grenze in Prozentpunkten, nicht Wertungspunkten. Nur im persönlichen Vergleich bei verfügbaren verlässlichen Werten berücksichtigt.
- `/vcf fight 60` – angenommene Kampfdauer in Sekunden
- `/vcf tooltip details` – Details, Attribute und Gründe; alternativ Umschalttaste
- `/vcf gear` – Ausrüstung, Taschen und Setboni
- `/vcf party on`, `/vcf party demo`, `/vcf party off` – bestehendes Gruppenmodul
- `/vcf lootinspect history` – bestehende Loot-Historie
- `/vcf rotation on` – experimentelles altes Hunter-Rotationsmodell bewusst optional; standardmäßig deaktiviert. `/vcf rotation off` deaktiviert es.

## Bewertungsmodell
Class Fit und Spec Fit sind normalisierte Modellwerte, keine Wahrscheinlichkeit, kein BiS-Rang und keine Upgrade-Prozentzahl. Der persönliche Upgrade-Score vergleicht tatsächlich ausgerüstete Gegenstände und verfügbare Slots, einschließlich einfacher bekannter Setboni und Verlust der Nebenhand beim Wechsel auf Zweihand. Er ist in Modellpunkten angegeben. Roh-DPS ist ausschließlich eine vereinfachte Autoattack-Schätzung (ohne vollständige Rotation, Zielmitigation, Pet-Skalierung). Andere Klassen haben keine vollständige DPS-/Heilungs-/Tanksimulation.

28 Profile aus neun Klassen, inklusive Katze/Bär. Separate Rollen, Waffenaffinitäten, situationsbezogene Gewichte und skalierte Levelprioritäten. Bekannte passive Attribute, normalisierte Sekundärwerte, physische vs. allgemeine Treffer/Krit, getrennte Heilung/Zauberschaden und Schulen, ausgewählte Talentheuristiken. Treffergrenzen werden nur im jeweiligen Kontext und bei verfügbaren Daten angewendet. Dual-Wield-Autoangriffe behalten einen vereinfachten Restnutzen. Expertise und Verteidigung sind vereinfachte Szenario-Grenzen, keine universellen Caps. Bekannte zeitlich begrenzte unbedingte Benutzen-Effekte können bei expliziter Dauer und Abklingzeit gemittelt werden; unbekannte oder bedingte Procs werden nicht erfunden. Unbekannte Effekte, fehlende Daten, gemischte Talente und nicht sicher vergleichbare Werte reduzieren die Sicherheit. Kein automatisches Würfeln. Gruppen-Fit und Loot Inspector verwenden die zentrale Engine; fremde Ausrüstung und Talente können weiterhin fehlen.

## Datengrundlage und Aktualisierung
Stand der Recherche: 9. Dezember 2026. Qualitative Prioritäten aus Forever-Klassenguides, Blizzard-Änderungen und Itemdaten; alle Gewichte sind unabhängig festgelegte heuristische Koeffizienten, keine übernommenen Simulationsergebnisse. Referenzen: Blizzard Forever Deep Dive und Hotfixes vom 7. Dezember 2026; Wowhead Forever BM-Hunter-Guide; ForeverDB Itemdaten und Klassenguides; Forever-spezifische Stat-Prioritäts-Guides. Überprüfte Item-IDs: 1155, 7714, 7717, 13965, 11815, 20130, 13039, 7713, 7720, 7726, 6469, 12791. Die Testdaten sind reduzierte, manuell rekonstruierte Beispiele, keine vollständigen Tooltip-Kopien oder vollständige Itemdatenbank. Keine automatisch übernommene BiS-Liste. Die dokumentierte ForeverDB-Bulk-API benötigt Zugang; keine automatische Online-Abfrage eingebaut.

Entwickler können `Tools/profiles.json` manuell nach Quellenprüfung aktualisieren und `python Tools/build_profiles.py` ausführen. `python Tools/build_profiles.py --check` validiert die generierte Datei. `texlua Tools/test.lua .` (aus dem Addon-Ordner) startet die Offline-Tests. Der Generator benötigt Python nur für die Entwicklung, nicht im Spiel. Ein produktiver automatischer GitHub-Workflow ist nicht eingerichtet.

## Teststatus / Grenzen
53 explizite Offline-Assertions, darunter 12 recherchierte Item-Referenzen, plus 500 synthetische Rankingfälle. Syntaxprüfung aller 12 Runtime-Lua-Dateien und der Testsuite. Der echte Client, seine geschützten Daten im Kampf, exakte lokalisierte Tooltipvarianten, Party-Events und die tatsächliche Trefferquote der Empfehlungen müssen praktisch geprüft werden. Keine 500 empirisch validierten echten Items; kein Anspruch auf vollständig kalibrierte Forever-Simulationen. Alpha-Build.
