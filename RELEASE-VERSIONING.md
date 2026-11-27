# VanitasClassFit – getrennte Software- und Datenbankversionierung

Dieses Patch-Paket ersetzt ausschließlich Build- und CI-Dateien. Es enthält keinen Lua-Quellcode und keine BiS-Datenbank. Es basiert auf dem Quellarchiv v0.6.1 und dem nachträglich bereitgestellten CurseForge-Workflow.

## Einmalige Einrichtung

1. ZIP in das Hauptverzeichnis des bestehenden Git-Repositorys entpacken. Vorhandene Dateien im Patch ersetzen, nicht das gesamte Repository löschen. Der versteckte Ordner `.github` muss mitkopiert werden.
2. Bestehende GitHub-Secrets `CURSEFORGE_API_TOKEN` und `CURSEFORGE_PROJECT_ID` sowie ggf. die Variable `CURSEFORGE_GAME_VERSION_IDS` unverändert lassen.
3. Änderungen committen und pushen:

```bash
git add .github/workflows/update-and-release.yml Tools/update_bis.py Tools/build_release.py Tools/release_state.py Tools/test_release_state.py RELEASE-VERSIONING.md
git commit -m "Separate addon and BiS database versioning"
git push origin main
```

4. Unter GitHub Actions > Build Forever database and release > Run workflow den Branch `main` wählen.
5. Für die einmalige Migration das Feld `existing_cf_file_id` auf `9848209` setzen, **nur wenn das letzte alte GitHub-Release-ZIP dem tatsächlich manuell veröffentlichten CurseForge-Archiv entspricht**. Der Workflow prüft, ob der aktuelle Lauf inhaltlich mit diesem alten GitHub-ZIP übereinstimmt. Wenn ja, speichert er die angegebene Datei-ID als Upload-Markierung (auch wenn bereits eine alte Upload-Markierung existiert). Keine neue Datei wird eingereicht. Die ID ist die Bestätigung des Autors und wird nicht über die CurseForge-API auf ihren Inhalt überprüft. Wenn der Inhalt bereits geändert ist, wird die ID ignoriert und ein echtes neues Release gebaut. Bei späteren Läufen Feld leer lassen.
6. Prüfe Actions und die Files-Ansicht in CurseForge. Ein erfolgreicher API-Upload ist noch keine Moderationsfreigabe.

## Versionen

- Softwareversion: `## Version: 0.6.1` in `VanitasClassFit/VanitasClassFit.toc`. Bei funktionalen Änderungen selbst erhöhen. Bei geänderten Laufzeitdateien ohne Erhöhung stoppt die Pipeline absichtlich.
- DB-Version: UTC-Datum der letzten erkannten Änderung der importierten Gegenstände, in `Data/BiSData.lua`. Bei reinem Codeupdate bleibt das Datum erhalten.
- Paketname: `VanitasClassFit-v0.6.1-db.20261128.<DB-Hash10>-<Inhalts-Hash12>.zip`.
- Der kurze DB-Hash unterscheidet mehrere Datenstände desselben Tages; der Inhaltshash unterscheidet den Gesamtinhalt. Die TOC behält die reine Softwareversion. Die vorhandene Ausgabe `/vcf bisinfo` zeigt Datum und Hash der Datenbank, die Softwareversion steht in der Addon-Liste.

## Automatik

Täglich um 03:17 UTC (04:17 MEZ / 05:17 MESZ), manuell oder bei Push relevanter Addon-Dateien auf `main` und bei `v*`-Tags. Die Daten werden jedes Mal importiert und validiert. Verglichen wird der Inhalt mit dem als Latest markierten GitHub-Release-ZIP. DB-Importdatum, Upstream-Rohdatenhash, Reihenfolge der Gegenstände, Markdown-/Textdokumentation und reine Workflow-Änderungen sind keine inhaltlichen Auslöser. Die Reihenfolge der Fundorte innerhalb eines Gegenstands bleibt relevant. Die Code-Version wird nicht automatisch hochgezählt. Versionsrückschritte werden blockiert.

Bei einem fehlgeschlagenen CurseForge-Upload ohne Markierung wird beim nächsten unveränderten Lauf dasselbe GitHub-ZIP erneut verwendet. Eine spätere DB-Änderung kann stattdessen einen neueren Release erzeugen. Ein sofortiger API-Duplikatfehler wird nur dann als vorhanden übernommen, wenn er ausdrücklich die bereits vorhandene Datei-ID und VanitasClassFit nennt. Andere Fehler werden nicht verschluckt. Asynchrone Ablehnungen nach zunächst erfolgreicher API-Antwort können weiterhin eine manuelle Prüfung erfordern. Ein vorhandener Marker bedeutet eingereicht/adoptiert, nicht genehmigt. Die Pipeline veröffentlicht weiterhin Beta-Dateien.

GitHub benötigt das bisherige Release-ZIP als Vergleichsbasis. Nicht löschen. Wenn kein Release vorhanden ist, wird ein Erstrelease erstellt. Alte Releases ohne Marker werden bei unverändertem Inhalt bis zur manuellen Übernahme blockiert. Der Workflow benötigt keine zusätzlichen Secrets. Die geplante Ausführung kann bei längerer Inaktivität von GitHub deaktiviert werden; Status gelegentlich prüfen. Spieler erhalten neue ZIPs über GitHub oder den CurseForge-Client, soweit diese genehmigt wurden und der Client für die Spielversion Updates anbietet.

## Prüfung

Lokal: `python -m unittest discover -s Tools -p test_release_state.py`.
Zehn Tests für Migration, unveränderte Daten, unterschiedliche Daten am selben Tag, manuelle Softwareversionen, DB-Datum, Retry, Downgrade-Schutz, unvollständige DB und ZIP-Vergleich. Synthetische Testgegenstände werden nicht ausgeliefert. Live-GitHub- und CurseForge-Aufrufe müssen im Repository getestet werden.
