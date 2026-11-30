# VanitasClassFit 0.7.1 – Update für das Git-Repository

Dieses Patch-Archiv enthält die geänderten Addon-Dateien, die aktualisierte GitHub-Actions-Pipeline und Tests. Es basiert auf den in der Unterhaltung bereitgestellten Versionen bis einschließlich v0.7.0 und Versioning Patch. Lokale Änderungen, die darüber hinausgehen, bitte vor dem Überschreiben per Git-Diff prüfen.

1. Archiv in das Hauptverzeichnis des bestehenden Git-Repositories entpacken, vorhandene Dateien ersetzen.
2. Alte BiS-Dateien entfernen (ein ZIP-Overlay löscht keine Dateien):

```powershell
git rm --ignore-unmatch VanitasClassFit/BiSEngine.lua VanitasClassFit/Data/BiSData.lua
```

Falls die Dateien unversioniert sind, zusätzlich bei Bedarf aus dem lokalen Arbeitsverzeichnis löschen. `Tools/update_bis.py` bleibt als historische Entwicklerdatei bzw. für alte Test-Fixtures vorhanden; der Workflow führt den Import nicht mehr aus.

3. Änderungen prüfen und übertragen:

```powershell
git add .github/workflows/update-and-release.yml Tools VanitasClassFit UPDATE-v0.7.1.md
git diff --cached --stat
git commit -m "v0.7.1 - Weapon fit, performance, settings; pause BiS"
git push origin main
```

4. Der Push startet den Workflow **Build VanitasClassFit and release**. Alternativ in GitHub Actions manuell starten. Der bisherige Migrationsparameter für CurseForge bleibt leer. Bestehende Secrets unverändert lassen.
5. Das Release heißt `VanitasClassFit-v0.7.1.zip`. Es gibt keinen DB-Suffix und keinen täglichen DB-Download. GitHub- und CurseForge-Publishing sowie Uploadmarker und Retry bleiben erhalten. Bei weiteren Softwareänderungen die TOC-Version manuell erhöhen.
6. Vor Ort alternativ das separate installierbare Spieler-ZIP verwenden: alten Addon-Ordner ersetzen und `/reload`. Kein Python, keine Datenbank, keine weiteren Addons erforderlich.

## Prüfung

- `texlua Tools/test_weapon_fit.lua`: Weapon-Fit-Regressionsfälle inkl. Schwanzstachel und Rute des Schlafwandlers.
- `texlua Tools/test_ui_cache.lua`: simulierte UI-Initialisierung, Einstellungen, Minimap ein/aus und Tooltip-Cache.
- `python -m unittest discover -s Tools -p test_release_state.py`: 12 Tests inkl. Übergang von DB-Release zu DB-freiem Release.
- Lua-Syntax mit texluac, YAML und Bash-Syntax geprüft. Die GitHub-Pipeline verwendet Lua 5.1 für dieselben Prüfungen.

Nicht live geprüft: WoW-Forever-Client (UI, tatsächliche FPS/Framezeiten), GitHub-Run und CurseForge-Upload. Weapon Fit verwendet heuristische Regeln, keine vollständigen Forever-Fähigkeitsformeln.
