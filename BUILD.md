# VanitasClassFit 0.6.1 – Release-Projekt

Dieses Archiv ist das Quellprojekt, kein installierbares Addon-Release. Die GitHub-Actions-Datei liegt unter `.github/workflows/update-and-release.yml`. Sobald das Projekt in einem GitHub-Repository mit aktivierten Actions und Release-Schreibrechten liegt, erzeugt der Workflow täglich, bei Versionstags oder auf manuelle Auslösung ein ZIP mit importierten Daten. Das ZIP ist danach ohne Zusatzinstallation verwendbar. Bei Fehlern wird kein neues Release veröffentlicht. Der Workflow wurde hier nicht live ausgeführt.

Der vollständige Download der öffentlichen WoWSims-JSON war in der Arbeitsumgebung nicht möglich. Deshalb liegt die Datenbank im Quellprojekt leer vor. `Tools/build_release.py` verweigert die Veröffentlichung einer leeren Datenbank. Die Mindestanzahl und Slot-Abdeckung sind Plausibilitätsprüfungen, kein Beweis für vollständige Live-Daten. Synthetische Testdaten werden nie ausgeliefert.

Die reguläre Spieler-Dokumentation befindet sich in `VanitasClassFit/README.md`.
