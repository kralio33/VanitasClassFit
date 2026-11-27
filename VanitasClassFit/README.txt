VanitasClassFit 0.2.0 — WoW Forever, Interface 16001
Installation: Ordner VanitasClassFit in den Interface/AddOns-Ordner der tatsächlich verwendeten WoW-Forever-Installation kopieren (alten Ordner ersetzen), /reload oder Neustart.
/vcf all, /vcf top3 — Klasseneignung
/vcf off, /vcf on — Addon deaktivieren/aktivieren
/vcf compare off, /vcf compare on — persönlichen Vergleich aus-/einschalten
/vcf profile — Profile der eigenen Klasse anzeigen
/vcf profile 1 (2, 3, ggf. 4) — Profil auswählen; standardmäßig erstes Profil, keine automatische Talenterkennung
/vcf debug — Fehlerausgabe umschalten

Vergleich: liest die ausgerüsteten Gegenstände bei jeder Tooltip-Auswertung; simuliert Ersatz je Slot, inklusive Ringen, Schmuck und Zweihandwaffen. Ausrüstungsset-ID bzw. Setname und DE/EN-Tooltip-Schwellen werden ausgewertet. Aktive Setboni werden angezeigt. Verlorene/gewonnene Boni werden einzeln angezeigt; einfache passive numerische Attributboni werden genau einmal gewichtet. Nicht bewertbare geänderte Effekte führen zu einer Warnung statt eines Gesamturteils. Werte sind gewichtete Punkte, keine DPS oder Prozent. Waffen-DPS hat eine heuristische Gewichtung. Keine Simulation von Procs, komplexen Seteffekten, Caps, Talenten, einzigartigen Gegenständen, Waffen-Skill, Verzauberungen oder allen Sonderregeln. Nicht erkannte Tooltip-Formate können zu fehlenden Werten führen. Keine Ausrüstung wird automatisch gewechselt. Deutsch/Englisch. Test mit simulierten englischen Tooltips für Setverlust und Seterhalt erfolgreich; nicht im laufenden Client getestet. Bei Fehlern /vcf debug und Tooltip/Fehlermeldung melden.

v0.3.0: Automatic talent profiles (default), using C_Traits. Reads the three
panes at each comparison; blends stat weights by invested points. Dominant
pane determines weapon role. A small named talent rule table is heuristic,
not a complete Forever talent database. If detection fails, manual profile
is used with a visible warning. /vcf auto restores automatic mode;
/vcf profile N overrides it; /vcf talents prints detected names and ranks.
/vcf hitcap 8 sets an optional personal hit target in percent (not a universal
cap); /vcf hitcap off disables it. Applied only when the role-specific API
returns a number and hit values are percentages, not ambiguous ratings.
No live client testing. Complex talent/set/proc interactions, level-specific
rating conversion, and exact DPS simulation are not implemented.

v0.4.0 - Loot Advisor and Equipment Analyzer
/vcf loot on/off toggles item-tooltip advice and a separate movable roll
monitor. No automatic Need/Greed/Pass or equipment changes. Group rules
always take priority. Unscored effects or unavailable data require review.
/vcf gear opens a scrollable equipment overview: item level, weighted
points, age relative to required character level, active set bonuses and
single-item upgrades found in regular bags. Age is not a BiS rating.
Empty optional weapon/relic slots are not treated as mandatory upgrades.
Bag upgrades use the current compare engine, not multi-item optimization.
No dungeon/AH database. Weapon skills, unique categories and complex
procs are not fully modeled. Client UI and event compatibility unverified.


0.5.1: Ein abgegrenzter Tooltip-Block mit kompakten Abschnitten.
/vcf tooltip compact - kompakte Ansicht (Standard)
/vcf tooltip details - detaillierte Ansicht
Die Berechnungsengine bleibt unverändert.

Version 0.6.1: BiS-Datenbank wird beim Release-Build erzeugt. /vcf bisinfo zeigt den Status. Vorschau-Builds ohne Datenbank unterstützen die übrigen Funktionen.
