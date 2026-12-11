# Visual Overhaul 2.0.0-alpha.2

Aktuelle Design-Änderungen und Bedienung: [VISUAL-OVERHAUL.md](VISUAL-OVERHAUL.md). Einstieg: `/vcf ui`.

# Intelligence Update 2.0.0-alpha.1

Aktuelle Änderungen, Bedienung und Grenzen: [INTELLIGENCE.md](INTELLIGENCE.md). Die nachfolgende Dokumentation beschreibt auch frühere Funktionen.

# VanitasClassFit

> **Dein persönlicher Ausrüstungsberater für WoW Forever.**  
> Nicht nur das Item zählt – sondern wie es zu deinem Charakter passt.

![Version](https://img.shields.io/badge/Version-2.0.0--alpha.2-7950a3) ![WoW](https://img.shields.io/badge/WoW-Forever-c49b49) ![Interface](https://img.shields.io/badge/Interface-16001-blue) ![Status](https://img.shields.io/badge/Status-Alpha-orange) ![Sprache](https://img.shields.io/badge/Sprache-DE%20%7C%20EN-green)

VanitasClassFit (VCF) ist ein eigenständiges World-of-Warcraft-Addon, das die Eignung von Gegenständen für verschiedene Klassen analysiert und persönliche Ausrüstungsempfehlungen auf Basis von Talenten, Attributen und Setboni erstellt. Es hilft dir, Loot einzuordnen, sinnvolle Upgrades zu erkennen und Schwachstellen deiner Ausrüstung zu finden.

**Keine zusätzlichen Addons erforderlich. Keine automatischen Würfe oder Ausrüstungswechsel.**

## Inhaltsverzeichnis

- [Neu in v0.7.1](#neu-in-v071)
- [Funktionsübersicht](#funktionsübersicht)
- [Installation](#installation)
- [Schnellstart](#schnellstart)
- [Funktionen im Detail](#funktionen-im-detail)
- [DPS-Prognose und Begleiter](#dps-prognose-und-begleiter)
- [Tooltip-Design](#tooltip-design)
- [Chatbefehle](#chatbefehle)
- [Unterstützte Klassen](#unterstützte-klassen)
- [Bewertungsgrundlagen](#bewertungsgrundlagen)
- [Kompatibilität und Grenzen](#kompatibilität-und-grenzen)
- [Fehlerbehebung](#fehlerbehebung)
- [Versionshistorie](#versionshistorie)
- [Tests und Entwicklungsstand](#tests-und-entwicklungsstand)
- [Roadmap](#roadmap)

## Neu in v0.7.1

### Weapon Fit Engine

Für physische Waffenprofile kombiniert VCF die bisherige normalisierte Attribut-/Waffenbewertung (40 %) mit Waffentyp (25 %), Tempo (15 %) und rollenspezifischen Synergien (20 %). Zauberwaffen und Attributwaffen werden weiterhin primär anhand ihrer Attribute eingeordnet. Die Regeln berücksichtigen Ein-/Zweihand, Nebenhand, den Waffentyp und das Level; bekannte Waffenspezialisierungstalente können die persönliche Bewertung beeinflussen. Allgemeine Klassenempfehlungen nutzen generische Spezialisierungsprofile, nicht die unbekannten Talente anderer Spieler. Die Werte sind Heuristiken, keine verifizierte DPS-Simulation. Levelgrenzen und Forever-spezifische Talente/Fähigkeiten sind nicht vollständig abgedeckt.

- Schwanzstachel (+3 Stärke, +3 Beweglichkeit, Tempo 1,80): Schurke vor Verstärkungsschamane im Regressionstest.
- Rute des Schlafwandlers (+11 Intelligenz, +10 Willenskraft): Zauber- und Heilerprofile bleiben vorn.
- Shift zeigt den Grund des Waffenprofils. Persönliche Ausrüstungspunkte verwenden die Waffenpräferenz zusätzlich zum DPS-Wert, die Rotationsprognose bleibt getrennt.

### Minimap und Einstellungen

Linksklick auf das VanitasClassFit-Symbol öffnet/schließt das Einstellungsfenster. Rechtsklick öffnet die Ausrüstungsanalyse. Linke Maustaste ziehen verschiebt das Symbol am Minimap-Rand. Das Fenster kann auch über `/vcf` bzw. `/vcf settings` geöffnet werden. `/vcf minimap on` blendet ein ausgeblendetes Symbol wieder ein. Einstellungen werden automatisch gespeichert. Im Fenster können Addon, Vergleich, Loot, DPS, automatische Talente, Tooltip-Modus und Minimap-Symbol umgeschaltet werden; Profil, Kampfzeit und Anzahl der angezeigten Klassen sind ebenfalls einstellbar. Weitere Parameter bleiben per Chatbefehl verfügbar.

### Performance

BiS-Suche vollständig aus dem Tooltip entfernt. Kurzlebige Caches für Talentprofil, Ausrüstung, Tooltip-Zeilen und deterministische Rotationssimulationen; begrenzte Cache-Größen, Aktualisierung bei relevanten Ereignissen. Wiederholte Loot-/Gear-Refreshs werden zusammengefasst. Taschen- und Loot-Scans berechnen keine Rotationssimulation, da ihre Empfehlung auf Punkten basiert. Der erste Aufruf eines neuen Items kann weiterhin Berechnungen erfordern. Kein Live-Performance-Benchmark.

### BiS und Dungeon Advisor pausiert

Die früheren gewichteten Ranglisten waren keine verlässlichen Forever-BiS-Listen. Wowhead veröffentlicht Forever-Guides, aber eine unterstützte öffentliche BiS-API und eine Erlaubnis zur automatischen Übernahme konnten nicht bestätigt werden. Daher sind BiS, Dungeon Advisor, Datenbankdatei und täglicher Import vorerst entfernt. Alte BiS-Befehle geben einen Hinweis aus. Die übrigen Funktionen benötigen keine externe Datenbank. Die CI baut und veröffentlicht bei relevanten Softwareänderungen; normale Release-Namen wie `VanitasClassFit-v0.7.1.zip`. Für eine Rückkehr des BiS-Features ist eine verlässliche, rechtlich nutzbare Datenquelle notwendig.

**Neu in Version 0.8.0:** Live Loot Inspector mit Gruppen-Würfelentscheidungen, Klassenfit-Wertung und Testmodus. Details: [LOOT-INSPECTOR.md](LOOT-INSPECTOR.md).

## Funktionsübersicht

| Funktion | Beschreibung |
| --- | --- |
| 🎯 Class Fit | Klassenübergreifende Itembewertung direkt im Tooltip |
| ⚔️ Equipment Comparison | Vergleich mit der aktuell getragenen Ausrüstung |
| 🧩 Set Bonus Engine | Erkennung aktiver, verlorener und neuer Setboni |
| 🌳 Talent Recognition | Automatische Talentbaumerkennung mit hybriden Profilen |
| 📊 Dynamic Weights | Dynamische Gewichtung der Attribute und ausgewählter Einzeltalente |
| 🎲 Loot Advisor | Persönliche Bedarf-/Gier-Empfehlung bei Gruppendrops |
| 🛡️ Equipment Analyzer | Eigenes Fenster zur Ausrüstungs- und Schwachstellenanalyse |
| 🎒 Inventory Scan | Suche nach einzelnen Ausrüstungsverbesserungen in den Taschen |
| ⚙️ Hit-Cap | Optionales individuelles Trefferchance-Ziel |
| 🏹 DPS-Prognose | Experimentelles Jäger-Rotationsmodell einschließlich Pet-DPS |
| 📈 Roh-DPS | Autoangriff-Differenz für Jäger, Krieger und Schurken |
| 🎨 Tooltip-Design | Abgegrenzter Block mit kompakter und detaillierter Ansicht |
| 🌐 Lokalisierung | Deutsche und englische Spieloberfläche |

## Installation

1. Das Release-Archiv `VanitasClassFit-v0.7.1.zip` entpacken.
2. Den enthaltenen Ordner `VanitasClassFit` in den Addon-Ordner der verwendeten WoW-Forever-Installation kopieren.
3. Bei einem Update den bisherigen Addon-Ordner ersetzen.
4. Spiel starten und VanitasClassFit in der Addon-Liste aktivieren. Bei laufendem Spiel `/reload` ausführen.

Die Verzeichnisstruktur sollte so aussehen:

```text
Interface/
└── AddOns/
    └── VanitasClassFit/
        ├── VanitasClassFit.toc
        ├── VanitasClassFit.lua
        ├── WeaponFit.lua
        ├── Rotation.lua
        ├── Media/
        ├── README.txt
        ├── README-DPS.md
        └── README.md (optional)
```

Einstellungen werden über `VanitasClassFitDB` in den SavedVariables gespeichert und bleiben beim Ersetzen des Addon-Ordners normalerweise erhalten.

## Schnellstart

Nach der Installation sind die allgemeine Bewertung, der Ausrüstungsvergleich, die automatische Talenterkennung und der Loot Advisor standardmäßig aktiv. Fahre mit der Maus über einen ausrüstbaren Gegenstand, um die zusätzlichen Informationen zu sehen.

| Befehl | Zweck |
| --- | --- |
| `/vcf talents` | Prüfen, ob die Talentverteilung erkannt wird |
| `/vcf gear` | Ausrüstungsübersicht öffnen |
| `/vcf all` | Alle bewertbaren geeigneten Klassen in der Detailansicht anzeigen |
| `/vcf` | Einstellungsfenster öffnen |

## Funktionen im Detail

### 1. Klasseneignung (Class Fit)

Das Addon analysiert Gegenstandswerte, Klassenbeschränkungen, Rüstungstypen und Waffenarten. Pro Klasse wird das am besten bewertete Profil angezeigt. Standardmäßig erscheinen die drei besten Klassen, mit `/vcf all` bis zu neun in der Detailansicht.

```text
────────────────────────
VanitasClassFit
Klasseneignung
Item-Ausrichtung: Zauber / Heilung
1. Priester – Heilig       84%
2. Druide – Wiederherstellung 77%
3. Magier – Arkan          68%
────────────────────────
```

Die Werte sind normierte heuristische Eignungswerte (0–100 %), keine Prozentwahrscheinlichkeiten und keine Aussage darüber, welches Gruppenmitglied das Item tatsächlich am dringendsten benötigt.

#### Neuer Bewertungsansatz ab 0.7.0

- `C_Item.GetItemStats` liefert strukturierte Werte, die über erkannten Tooltip-Werten Vorrang haben. Fehlende Werte werden weiterhin aus dem Tooltip ergänzt; die Quellen werden nicht addiert. Die API kann je nach Client und Effekt unvollständig sein.
- Die Item-Ausrichtung unterscheidet Zauber/Heilung, physischen Kampf, Tank und gemischte Werte. Rollenfremde Profile erhalten einen Abschlag. Waffen-DPS zählt bei der Klasseneignung nur für passende Angriffsrollen und nicht für zauberorientierte Waffen.
- Attributgewichte werden je Attribut gegen das höchste Profilgewicht normalisiert. Unter Stufe 40 erhalten Intelligenz und Willenskraft bei Zauber- und Heilprofilen einen heuristischen Bonus. Die Stufe ist die Mindeststufe des Gegenstands (ersatzweise Charakterstufe).
- Shift zeigt die zwei wichtigsten Attributbeiträge je Klasse sowie die ausgelesenen Werte und deren Quelle. Ein mögliches persönliches Upgrade mit rollenfremder Ausrichtung führt zu einer Prüfempfehlung statt automatisch zu Bedarf.
- Persönliche Punkte behalten ihre separate Gewichtung; die Waffenbewertung berücksichtigt die Zauber-Ausrichtung und ignoriert reguläre Waffen-DPS bei Druiden. Seit 0.7.1 ergänzt Weapon Fit die Bewertung. DPS-Rotationsformeln wurden nicht geändert.

Regressionstest: Rute des Schlafwandlers (+11 Intelligenz, +10 Willenskraft, 23,75 Waffen-DPS): Priester, Druide und Magier liegen im Modell vorn, Jäger dahinter, Krieger nicht in der Empfehlung. Das ist keine verifizierte BiS-Liste.

### 2. Persönlicher Ausrüstungsvergleich

VCF liest deine getragene Ausrüstung aus und simuliert den Austausch eines passenden Gegenstands. Bei Ringen und Schmuck werden beide Plätze berücksichtigt; auch Wechsel auf Zweihandwaffen werden modelliert. Es findet kein tatsächlicher Ausrüstungswechsel statt.

Die Differenz der gewichteten Punkte zeigt eine Verbesserung oder Verschlechterung relativ zum aktiven Profil. Ein höherer Score bedeutet nicht automatisch einen entsprechend höheren Schaden pro Sekunde.

### 3. Setboni

VCF ermittelt Setzugehörigkeiten und verfügbare Setbonus-Schwellen aus Iteminformationen und Tooltips. Beim simulierten Wechsel werden aktive, wegfallende und neu aktivierte Boni verglichen. Unterstützte numerische Attributboni fließen in die Bewertung ein. Unbekannte geänderte Effekte führen zu einer Warnung.

**Beispiel (fiktiv):** Ein neues Paar Handschuhe bringt 10 zusätzliche Bewertungspunkte. Gleichzeitig geht ein Setbonus im Wert von 25 Punkten verloren. Der Gesamtwechsel ergibt somit −15 Punkte, obwohl das neue Item allein besser erscheint.

### 4. Automatische Talenterkennung

Seit v0.4.1 werden Talentgruppen über `C_ClassTalents.GetActiveConfigID()`, `C_Traits.GetGroupDisplayInfoByTreeID()`, `C_Traits.GetGroupCurrencyInfo()` und `C_Traits.GetNodeInfo()` ausgewertet. Die frühere Zuordnung über Bildschirmkoordinaten wurde ersetzt. `/vcf talentdebug` liefert Diagnoseinformationen; ein Erfolg im Live-Client ist noch nicht bestätigt.

Die moderne `C_Traits`-API wird verwendet, um Talentbäume, investierte Punkte sowie verfügbare Talente und Ränge auszulesen. Die Gewichtungen der drei Hauptprofile werden anhand der Punkteverteilung gemischt. Der dominante Baum bestimmt die Waffenrolle; ausgewählte Einzeltalente verändern zusätzlich einzelne Gewichtungen.

Beispiel: Bei einer Verteilung von 18 / 6 / 2 Punkten werden die drei Hunter-Profile entsprechend ihrer Anteile gemischt. Nicht erkannte Talentdaten führen zu einem manuellen Ersatzprofil mit Hinweis. Für Druiden existiert zusätzlich ein manuell auswählbares Bärenprofil.

Mit `/vcf profile 1` wird die Automatik durch das gewählte Profil ersetzt; `/vcf auto` aktiviert sie erneut. Die Bewertung wird bei erneuter Analyse aktualisiert; die geöffneten Übersichten reagieren auf registrierte Talent- und Ausrüstungsereignisse.

### 5. Loot Advisor

Bei unterstützten Gruppen-Loot-Ereignissen erscheint ein separates, verschiebbares Fenster. Zusätzlich steht die Empfehlung im Item-Tooltip zur Verfügung, sofern der persönliche Vergleich aktiv ist.

| Empfehlung | Bedeutung |
| --- | --- |
| 🟢 Bedarf | Persönliches, bewertbares Upgrade |
| ⚪ Gier / Passen | Kein Upgrade oder derzeit nicht tragbar |
| 🟡 Prüfen | Daten fehlen, kein direkter Platz oder unbekannte Effekte |
| 🟡 Upgrade – Bedarf nicht verfügbar | Verbesserung, aber die Bedarf-Option ist laut verfügbarer Information nicht möglich |

**Gruppenregeln haben immer Vorrang.** Das Addon würfelt nie selbstständig und beurteilt derzeit nicht die tatsächliche Ausrüstung anderer Spieler.

### 6. Equipment Analyzer

Mit `/vcf gear` öffnest du eine scrollbare Ausrüstungsübersicht. Sie enthält das aktive Profil, den Gesamtpunktwert, Gegenstandsnamen, Itemlevel, Punkte je Platz, aktive Setboni und bis zu drei priorisierte Plätze zur Überprüfung.

| Kennzeichnung | Bedeutung |
| --- | --- |
| Levelnah | Mindeststufe liegt weniger als fünf Stufen unter dem Charakterlevel |
| Prüfen | Mindeststufenabstand von fünf bis neun Stufen |
| Älter | Mindeststufenabstand von mindestens zehn Stufen |
| Leer | Unbesetzter regulärer Ausrüstungsplatz |
| Optional / abhängig | Nebenhand oder Fernkampf-/Reliktplatz ohne zwingenden Upgrade-Bedarf |
| Zweihandwaffe | Leere Nebenhand bei getragener Zweihandwaffe |
| Effekt prüfen | Nicht vollständig bewerteter Spezialeffekt |
| Taschen-Upgrade +X | Konkrete bewertbare Verbesserung im Inventar |

Das Alter ist lediglich ein Hinweis, keine BiS-Bewertung. Ein niedrigstufiges Item kann weiterhin hervorragend sein. Fehlende Itemdaten werden separat kenntlich gemacht.

### 7. Inventar-Scan

Die regulären Taschen werden nach Ausrüstungsalternativen durchsucht. Jeder Kandidat wird mit der bestehenden Vergleichsengine inklusive Setbonusänderungen geprüft. Sichere positive Einzelwechsel werden bei der Schwachstellenanalyse priorisiert. Die Bank und mehrere gleichzeitig notwendige Itemwechsel werden noch nicht optimiert.

### 8. Optionales Hit-Cap

Mit `/vcf hitcap 8` lässt sich beispielsweise ein individuelles Trefferchance-Ziel von acht Prozent setzen. Das ist kein universell gültiger WoW-Forever-Cap. Die Option greift nur, wenn passende Trefferchance-Daten verfügbar sind und die Trefferwerte eindeutig als Prozentwerte interpretiert werden können. `/vcf hitcap off` deaktiviert die Begrenzung.

## DPS-Prognose und Begleiter

Seit v0.4.1 gibt es zusätzlich zu den gewichteten Punkten eine Roh-DPS-Differenz automatischer Angriffe für Jäger, Krieger und Schurken. Seit v0.5.0 ergänzt eine separate Rotationsengine (`Rotation.lua`) diese Anzeige für Jäger. Beide Werte sind Modellschätzungen, keine gemessenen Kampfwerte. Die Loot-Empfehlung basiert weiterhin auf der Punktebewertung.

### Jäger-Rotation

- Schlangenbiss aufrechterhalten, anschließend Gezielter Schuss und Arkaner Schuss nach Verfügbarkeit.
- Automatische Schüsse zwischen aktiven Fähigkeiten; GCD, Zauberzeit, Abklingzeit und Schussverzögerung werden angenähert.
- Begrenztes Mana, Manaregeneration und erkannte Fähigkeitsränge.
- Vergleich des aktuellen und simulierten Equipments einschließlich unterstützter passiver Setboni.

### Begleiterschaden

Der aktive Begleiter liefert die Basiswerte für seine automatischen Angriffe. Erkannte Autocast-Ränge von Beißen und Klaue teilen sich ein Fokusbudget (angenommen 5 Fokus pro Sekunde). Die aktive Kampfzeit ist einstellbar. Pet-Skalierung mit Spielerattributen, Raserei, Zorn des Wildtiers und weitere Spezialfähigkeiten sind noch nicht vollständig modelliert. Zusätzliche Pet-DPS können manuell angegeben werden, dürfen jedoch nicht bereits enthaltene Effekte doppelt zählen.

### Standardszenario und Grenzen

| Einstellung | Standard | Bereich |
| --- | --- | --- |
| Kampfdauer | 60 Sekunden | 10–300 Sekunden |
| Physische Schadensreduktion | 20 % | 0–90 % |
| Pet-Angriffszeit | 100 % | 0–100 % |
| Zusätzliche Pet-Roh-DPS | 0 | 0–10.000 |
| Grundtrefferchance | 95 % | Modellannahme |

60 Sekunden, voller Manavorrat, konstante Kampf-Mana-Regeneration, 20 % physische Schadensreduktion, 95 % Grundtrefferchance, aktiver Pet 100 % Angriffszeit. Keine Bewegungen. GCD, Castzeit, Abklingzeiten, Auto-Schuss-Verzögerung, Manakosten und anteilige Gift-Ticks werden angenähert. Priorität: Schlangenbiss, Gezielter Schuss, Arkaner Schuss. Keine optimierte Rotation. Bekannte klassische Spell-IDs werden abgefragt; abweichende Forever-IDs können fehlen. Schaden und Kosten orientieren sich an https://forever-codex.com/classes/hunter/; einzelne Rangwerte, AP-Koeffizienten und Pet-Rangwerte sind unbestätigte Annahmen. Unterstützte Talente: Sperrfeuer und Verbesserter Arkaner Schuss, sofern erkannt. Live-Fernkampfschaden und Pet-Nahkampfschaden dienen als Basis; gearbedingte Änderungen an Waffen-DPS, Tempo der Waffe, AP, Beweglichkeit, Intelligenz, MP5 und erkannten passiven Setboni werden angenähert. Krit und Trefferchance aus aktuellen API-Werten bleiben beim Itemtausch konstant; Rating- und Attributkonversionen dafür fehlen. Pet-Autoangriff und erkannte aktive Autocast-Ränge von Beißen/Klaue mit gemeinsamem Fokusbudget (angenommen 5/s) werden modelliert. Pet-AP-Skalierung mit Spieler-Gear, Pet-Krit/Treffer, temporäre Buffs, Procs, weitere Fähigkeiten (inkl. Falke), Nahkampfrotation und komplexe Setboni fehlen. Pet-Zusatz-DPS nur für nicht bereits enthaltene Effekte verwenden. Die alte Roh-DPS-Anzeige bleibt getrennt erhalten.

Mit `/vcf rotation` erhältst du die DPS-Aufteilung, Schussanzahl, verbleibendes Mana sowie die Anzahl erkannter Spieler- und Pet-Fähigkeiten. Bei fehlenden Rotationsdaten kann die Prognose ausfallen.

## Tooltip-Design

Ab v0.6.2 begrenzen zwei grafische Texturen den Addon-Block. Die Textur benötigt keine Unicode-Linienzeichen. Im kompakten Modus stehen maximal drei Klassen, das persönliche Talentprofil, der beste Ausrüstungsplatz nach Punkten, die DPS-Differenz (falls verfügbar), und die Loot-Empfehlung. Alternative Plätze erscheinen als kurze Zeilen. Setbonusänderungen und Warnungen bleiben sichtbar.

| Modus | Beschreibung |
| --- | --- |
| Kompakt (Standard) | `/vcf tooltip compact`; maximal drei Klassen, kurze Alternativen |
| Details | Shift halten oder `/vcf tooltip details`; ersetzte Items, ausführliche Slotvergleiche, Modellhinweise und Waffenprofilgründe |

Falls der Client den offenen Tooltip beim Drücken von Shift nicht neu aufbaut, mit gedrückter Taste erneut über das Item fahren. `/vcf all` erweitert die Detailansicht auf bis zu neun Klassen; `/vcf top3` begrenzt sie auf drei. Pet-DPS erscheinen nur bei einer unterstützten Jägerrotation mit aktivem, lebendem Pet. Bei identischem Pet-DPS wird der Wert nicht wiederholt. Null-Differenzen sind neutral. Die DPS-Modelle selbst sind unverändert experimentell.

```text
VanitasClassFit
Klasseneignung
1. Jäger – Treffsicherheit

Deine Ausrüstung
Tierherrschaft / 26 / 0 / 0
Bester Platz (Punkte)            Fernkampf / Relikt
Punkte                           +42,6
DPS-Prognose (Modell)             +9,5 DPS
Gesamt-DPS                 83,7 > 93,2
Davon Pet-DPS                     19,6

Loot-Empfehlung
Bedarf – persönliches Upgrade
Shift halten für Details
```

Fiktives Beispiel. BiS-Ränge werden seit v0.7.1 nicht mehr angezeigt.

## Chatbefehle

| Befehl | Beschreibung |
| --- | --- |
| `/vcf` / `/vcf settings` | Einstellungsfenster öffnen |
| `/vcf minimap on` / `/vcf minimap off` | Minimap-Symbol ein-/ausblenden |
| `/vcf on` / `/vcf off` | Addon-Bewertung aktivieren / deaktivieren |
| `/vcf top3` | Drei beste Klassen anzeigen |
| `/vcf all` | Bis zu neun geeignete Klassen in der Detailansicht anzeigen |
| `/vcf compare on` / `/vcf compare off` | Persönlichen Vergleich umschalten |
| `/vcf profile` | Verfügbare Profile auflisten |
| `/vcf profile 1` … `/vcf profile 4` | Manuelles Profil wählen (soweit vorhanden) |
| `/vcf auto` oder `/vcf profile auto` | Automatische Profilwahl aktivieren |
| `/vcf talents` | Erkannte Talentpunkte, Namen und Ränge anzeigen |
| `/vcf hitcap 8` | Trefferchance-Ziel setzen (0–30 %, Dezimalpunkt möglich) |
| `/vcf hitcap off` | Trefferchance-Ziel deaktivieren |
| `/vcf loot on` / `/vcf loot off` | Loot Advisor umschalten |
| `/vcf gear` | Ausrüstungsübersicht öffnen |
| `/vcf talentdebug` | Talentdiagnose ausgeben |
| `/vcf dps on` / `/vcf dps off` | DPS-Anzeige umschalten |
| `/vcf rotation` | Jäger-Rotationsdetails ausgeben |
| `/vcf fight 60` | Kampfdauer einstellen (10–300 Sekunden) |
| `/vcf targetarmor 20` | Physische Schadensreduktion einstellen (0–90 %) |
| `/vcf petuptime 100` | Pet-Angriffszeit einstellen (0–100 %) |
| `/vcf petextra 0` | Zusätzliche Pet-Roh-DPS einstellen (bis 10.000) |
| `/vcf tooltip compact` | Kompakte Ansicht |
| `/vcf tooltip details` | Detaillierte Ansicht |
| `/vcf debug` | Diagnoseausgaben umschalten |

## Unterstützte Klassen

Neun Klassen, 27 Haupttalentprofile und ein zusätzliches Bärenprofil sind im Quellcode hinterlegt.

| Klasse | Profil 1 | Profil 2 | Profil 3 | Zusatzprofil |
| --- | --- | --- | --- | --- |
| Krieger | Waffen | Furor | Schutz | — |
| Paladin | Heilig | Schutz | Vergeltung | — |
| Jäger | Tierherrschaft | Treffsicherheit | Überleben | — |
| Schurke | Meucheln | Kampf | Täuschung | — |
| Priester | Disziplin | Heilig | Schatten | — |
| Schamane | Elementar | Verstärkung | Wiederherstellung | — |
| Magier | Arkan | Feuer | Frost | — |
| Hexenmeister | Gebrechen | Dämonologie | Zerstörung | — |
| Druide | Gleichgewicht | Wilder Kampf | Wiederherstellung | Wilder Kampf (Bär) |

## Bewertungsgrundlagen

Die persönlichen Punkte basieren auf gewichteten Attributen, rollenabhängiger Waffenbewertung und unterstützten aktiven Setboni. Vereinfacht gilt:

```text
Itemwert = Summe(Attribut × Profilgewicht) + Waffenbewertung
Ausrüstungswert = Summe(Itemwerte) + bewertbare Setboni
Upgrade = simulierter Ausrüstungswert − aktueller Ausrüstungswert
```

Die allgemeine Klasseneignung ist davon getrennt: Sie nutzt einen normalisierten Attributscore mit zusätzlichen heuristischen Rüstungs- und Waffenfaktoren. Die beiden Scores sind nicht direkt miteinander vergleichbar.

Unterstützte Werte umfassen Stärke, Beweglichkeit, Ausdauer, Intelligenz, Willenskraft, Angriffskraft, Distanzangriffskraft, Zaubermacht, Heilung, kritische Treffer, Trefferchance, Tempo, Verteidigung, Ausweichen, Parieren, Blocken, Mana pro fünf Sekunden und Rüstung. Tooltip-Format und Datenverfügbarkeit bestimmen, welche Werte zuverlässig erfasst werden.

## Kompatibilität und Grenzen

- Zielclient: WoW Forever, deklarierte Interface-Version `16001`.
- Moderne Schnittstellen wie `C_Item`, `C_Traits`, `C_Container` und `TooltipDataProcessor` werden verwendet.
- Deutsch und Englisch; weitere Sprachen sind nicht gezielt unterstützt.
- Alpha-Version: Die tatsächliche Client-, UI- und Ereigniskompatibilität ist noch nicht im laufenden Spiel bestätigt.
- Gewichtungen, Waffen-DPS-Faktoren, Rüstungs- und Waffeneignung sind heuristisch, nicht vollständig anhand der Forever-Spielmechaniken validiert.
- Komplexe Seteffekte, Procs, Spezialfähigkeiten, Verzauberungen, Waffen-Skill, einzigartige Gegenstandsbeschränkungen und Talent-Synergien werden nicht vollständig modelliert.
- Experimentelle Jäger-DPS-Prognose, keine exakte DPS-, HPS- oder Tank-Simulation; keine vollständige levelabhängige Umrechnung aller Kampfwertungen.
- Unbekannte Tooltip-Formate können zu fehlenden oder falsch interpretierten Attributen führen.
- Keine vollständige Loot-Datenbank, kein Auktionshausvergleich und keine globale Ausrüstungsoptimierung.

Die Empfehlungen sind Entscheidungshilfen und ersetzen weder die Prüfung besonderer Itemeffekte noch die Absprache mit der Gruppe.

## Fehlerbehebung

| Problem | Vorgehen |
| --- | --- |
| Addon fehlt in der Liste | Ordnerstruktur prüfen; sicherstellen, dass die `.toc` direkt in `VanitasClassFit` liegt |
| Keine Tooltip-Bewertung | `/vcf on`, `/reload`; unterstützten ausrüstbaren Gegenstand prüfen |
| Kein persönlicher Vergleich | `/vcf compare on` |
| Talente werden nicht erkannt | `/vcf auto`, `/vcf talents`, `/vcf talentdebug`; ersatzweise `/vcf profile N` mit gültiger Profilnummer |
| Keine DPS-Prognose | `/vcf dps on`, `/vcf compare on`; als Jäger Fernkampfwaffe und `/vcf rotation` prüfen |
| Tooltip zu ausführlich | `/vcf tooltip compact` |
| Kein Loot-Fenster | `/vcf loot on`; Gruppen-Loot-Ereignis und Client-Kompatibilität prüfen |
| Falsche oder fehlende Setboni | Vollständigen Gegenstands- und Set-Tooltip prüfen und Fehler melden |
| Fehlende Itemdaten | Gegenstand erneut öffnen, Daten laden lassen und Auswertung wiederholen |

Für eine hilfreiche Fehlermeldung `/vcf debug` aktivieren und den Fehler reproduzieren. Bei Bedarf Lua-Fehler über `/console scriptErrors 1` einschalten und `/reload` ausführen. Eine Meldung sollte Addon-Version, Client-Version, Sprache, Klasse, Level, Talentprofil, Itemlink, erwartetes und tatsächliches Verhalten sowie den vollständigen Fehlertext enthalten. Diagnose anschließend wieder deaktivieren.

## Versionshistorie

| Version | Änderungen |
| --- | --- |
| **0.7.0** | Strukturierte Attributerkennung, rollenspezifischer ClassFit, normalisierte Scores, Erklärungen und Loot-Prüfhinweise |
| 0.6.2 | Grafische Tooltip-Trennlinien, Shift-Details, bedingte DPS-Zeilen und vollständige BiS-Ränge |
| 0.6.1 | Automatisierter Build, Datenbankprüfung und bisinfo |
| 0.6.0 | BiS-Engine, Importer, Ranglisten, Dungeon Advisor (Datenimport erforderlich) |
| 0.5.1 | Tooltip-Redesign mit abgegrenztem Block und zwei Anzeigemodi |
| 0.5.0 | Jäger-Rotationsmodell, Mana- und Pet-Fokusmodell, DPS-Dokumentation |
| 0.4.1 | Überarbeitete Talentgruppen-Abfrage, Diagnose und Roh-DPS-Differenz |
| 0.4.0 | Loot Advisor, Ausrüstungsfenster, Schwachstellenanalyse, Inventar-Scan, ereignisbasierte Aktualisierung |
| 0.3.0 | Automatische Talenterkennung, hybride Profile, ausgewählte Talentregeln, optionales Hit-Cap |
| 0.2.0 | Persönlicher Ausrüstungsvergleich, Setbonus-Erkennung und Wechsel-Simulation |
| 0.1.0 | Klassenübergreifende Itembewertung im Tooltip |

## Tests und Entwicklungsstand

Für v0.7.1: isolierte Weapon-Fit-Regressionen (inkl. Schwanzstachel und Rute des Schlafwandlers), Python-Release-Tests inklusive Migration ohne DB, Lua-Syntaxprüfung und ZIP-Integrität. Keine Messung oder UI-Prüfung im Spiel und kein echter CurseForge-Upload durchgeführt.

Für 0.7.0 wurden Lua-Syntax und isolierte Tests zur Rute des Schlafwandlers, API-Priorität, Waffentempo, Rollen-Ausrichtung und Waffen ohne Attribute mit Lua 5.4 geprüft. Kein Live-Test im Forever-Client; die Gewichte und API-Abdeckung bleiben zu validieren.

Laut bisheriger Release-Dokumentation wurden Lua-Syntax, ZIP-Integrität und isolierte Modelle für Setverlust, Seterhalt, Waffen-Upgrades, Mana, Pet-Uptime und DPS-Komponentensummen geprüft. Ein Live-Test im WoW-Forever-Client steht aus. In v0.6.1 werden Import und Packaging mit synthetischen Testdaten geprüft; der Live-Import war in der Erstellungsumgebung nicht möglich. Die GitHub-Pipeline wurde nicht live ausgeführt.

## Roadmap

Geplante Ideen, noch nicht Bestandteil der aktuellen Version:

- [ ] Vollständige Tests im WoW-Forever-Client und Korrektur der Bewertungsregeln
- [ ] DPS-Koeffizienten anhand von Forever-Kampfdaten validieren
- [ ] Pet-Skalierung, Raserei, Zorn des Wildtiers, weitere Fähigkeiten und dynamische Krit-/Trefferwerte
- [ ] Rotationsmodelle für weitere Klassen
- [ ] Inventar-Optimierer für kombinierte Itemwechsel und Setkombinationen
- [ ] Questbelohnungsvergleich
- [ ] Erweiterte Setbonus-, Proc- und Waffenanalyse
- [ ] Spielstilprofile für Leveling, PvE, PvP und Farming
- [ ] Dungeon- und Boss-Loot-Datenbank mit persönlichen Upgrade-Empfehlungen
- [ ] Auktionshaus-Berater und Preis-Leistungs-Bewertung
- [ ] Gruppenbezogene Loot-Eignung, soweit die API dies erlaubt
- [x] Grafische Basiseinstellungen und Minimap-Button
- [ ] Ausrüstungshistorie und weitere modulare Architektur
- [ ] Verifizierte und zur Weiterverbreitung geeignete Forever-BiS-Quelle

---

**VanitasClassFit · v0.7.1 · Alpha**  
Ein unabhängiges Community-Addon für WoW Forever. Keine offizielle Zugehörigkeit zum Spielbetreiber. Eine Lizenz wurde bislang nicht festgelegt.


## 1.0.0-beta.1: Integrated Party Frames
See [PARTY-FRAMES.md](PARTY-FRAMES.md) for installation, changes and limitations.
