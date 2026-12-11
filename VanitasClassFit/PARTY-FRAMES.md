# VanitasClassFit 1.0.0-beta.1 — Party Frames

Local test release based on the official GitHub Actions artifact for v0.8.0 (artifact 15471293936, commit adaf3234953f651f32cc2670bbe21cad95de4697). Interface 16001. No GitHub writes or publication.

## Installation / DE
1. WoW schließen. Optional vorhandenen AddOn-Ordner sichern. Den Ordner VanitasClassFit aus dem ZIP in `_forever_/Interface/AddOns/` kopieren. Der .toc muss direkt in diesem Ordner liegen. Das separate VanitasPartyFrames deaktivieren oder entfernen, um doppelte Rahmen zu vermeiden.
2. Vorhandene VanitasClassFitDB bleibt erhalten. Alte PartyFrames-Einstellungen werden nicht automatisch importiert. Das neue Modul und das Verbergen der Blizzard-Rahmen sind zunächst deaktiviert.
3. `/vcf` → Erweiterte Gruppenanzeige aktivieren; über Gruppenanzeige einstellen die Module konfigurieren. `/vcf party demo` öffnet eine Solo-Vorschau mit fiktiven Daten und drei auswählbaren Gegenständen. Nochmals ausführen schließt sie.
4. Für den Ersatz der Blizzard-Rahmen die entsprechende Option erst nach einem erfolgreichen Praxistest einschalten. Änderungen an geschützten Rahmen werden außerhalb des Kampfes angewendet. Nur 5er-Gruppen, keine Raid-Rahmen.

## Features
- Class Fit, Weapon Fit, Rotation/DPS, Ausrüstungsanalyse, Tooltip, Minimap and personal Loot Advisor from v0.8.0 retained. The party module uses the same Class Fit engine, with optional dominant talent tree profile.
- Secure click-to-target party frames; portraits or class icons; HP/resources; XP; level, leader, role, class, talent focus, offline/dead/range and target indication. Optional compact layout, cast, pet, target, aura icons (up to 5 harmful + 5 helpful). Protected values remain subject to client restrictions; missing data are not invented.
- Read-only live loot choices (Need, Greed, Pass, Disenchant, and off-spec / transmog if provided by the API), roll numbers, winner, Fit score, group rank, warnings and explanatory hover tooltip. Previous/next arrows change selected active roll. Completed rolls linger 8/12/20 seconds (default 12). The standalone live Inspector remains usable if party loot display is not active. The original personal Loot Advisor is independent.
- Modern and legacy LootHistory supported; localized chat fallback only for exact, unambiguous active item links. Ambiguous identical-item chat is ignored. The client may withhold decisions or numbers; 'not visible' is distinct from pending. If both modern and provisional roll identifiers cannot be linked uniquely, duplicate entries may temporarily be visible.
- Detailed item tooltip (Shift or always detailed) adds party suitability ranking. Score is heuristic, not entitlement or actual upgrade. Own upgrade points use the existing equipment comparison; peer upgrade points only when a visible single armor/accessory slot and a shared specialization are available, without sets, special effects or weapon combinations. Unknown values omitted; peer deltas are partial and marked uncertain. No full equipment exchange or inspection requests are sent.
- Loot history (last 30 completed rolls, if enabled) with winner counts since entering world, not a complete dungeon loot audit. Does not track personal loot or unreported rolls; no claim that winning equals an upgrade.
- Sharing XP and talent focus is opt-in. Party members need this version with the party module and sharing enabled. The protocol is `VCFParty2`; peer messages are validated against party roster and level, expire after 45 seconds. No gear sync, no network outside WoW addon messaging. The reported data are self-reported, not independently verified. No auto-roll or chat announcements.
- The party module cancels its ticker and unregisters its events when disabled. The Inspector stops its tracking if neither display needs it. The base addon retains its existing events and tooltip behaviour.

## Commands
`/vcf party` settings; `on` / `off` enable/disable; `demo` solo preview; `lock` / `unlock` drag title; `share on/off`; `replace on/off`; `scale 0.65–1.5`; `reset`. Prefix every subcommand with `/vcf party`.
`/vcf lootinspect history` opens history; `lootinspect on/off` controls standalone inspector; `loottest` toggles its original demo. `/vcf off` master disable; `/vcf on` restore. Existing commands retained.

## Verification
All 9 Lua files compile with texluac. 18 offline integration tests with mocked WoW APIs passed: initial load, class/spec evaluator, module activation/deactivation and combat deferral, settings, preview, synchronization and validation, legacy/modern loot, GUID matching, chat fallback/duplicate ambiguity, history/expiry, group ranking, compact and extra rows. These tests are not a real WoW-client test. In particular secure frame taint, protected health/power/casts/aura behaviour, exact Forever API availability, actual layout and real loot rolls require verification in-game. No release or Git commit was made.
