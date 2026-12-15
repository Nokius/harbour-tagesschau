# Changelog

Format nach [Keep a Changelog](https://keepachangelog.com/de/1.1.0/),
Versionierung nach [SemVer](https://semver.org/lang/de/).

## [0.3.0] - 2026-12-15

### Hinzugefügt
- Volltextsuche über die `api4`-Endpunkte (Suchseite).
- Favoriten: Artikel per Kontextmenü markieren/entmarken, Favoriten-Seite
  mit „Alle entfernen".

### Behoben
- Weiße Seite beim Start: `NewsDelegate` importierte `api.js`; die
  Fehlermeldung aus der Delegation machte den Komponententyp
  „unavailable" und leerte das Hauptfenster. Delegation ist jetzt
  silikarein, Bookmark-Logik liegt in den Elternseiten.
- `api.js` vollständig (23 Funktionen, ES5) – Details-, Suche- und
  Regionalansicht liefen zuvor durch fehlende Funktionen leer.

### Entfernt
- `nemo-qml-plugin-keepalive` aus der RPM-Spec (existiert in keinem
  Sailfish-OS-Repository, blockierte den Build).

### Bekannte Einschränkung
- Favoriten sind session-basiert (in Speicher); Persistenz folgt
  in einer Folgeversion.

## [0.2.0] - 2026-12-09

### Hinzugefügt
- Umstieg auf die aktuelle tagesschau-API (`api2u`), gemeinsames Datenmodul `qml/js/api.js`.
- Rubrikenseiten (Inland, Ausland, Wirtschaft, Wissen, Wetter) mit Nachladen älterer Meldungen.
- Regionalnachrichten für alle Bundesländer.
- Artikelansicht mit Text, Überschriften, Zitaten, Infoboxen, Galerien, Video/Audio, verwandten Artikeln.
- Video-Seite (Livestream, Sendungen, Videos) und Audio-Seite (Podcasts).
- Medienwiedergabe mit Play/Pause, Spulen und Bildschirm-wach-halten.
- Cover zeigt die Top-Meldungen und kann aktualisieren.
- Ladeanzeigen, Fehlermeldungen, „Im Browser öffnen“, „Link kopieren“.
- Sailjail-Berechtigungen, `LICENSE`, `DISCLAIMER.md`, dieses Changelog.

### Geändert
- Skalierbares Layout statt fester Pixelbreiten; Theme-Icons statt QtGraphicalEffects.
- Impressum/Datenschutz/Kontakt verlinken auf tagesschau.de (alte JSON-Endpunkte entfallen).
- RPM-Spec aufgeräumt (ohne Spectacle-YAML), Version wird an die App übergeben.

### Entfernt
- Platzhalterseiten der alten Version, Bilder- und Kultur-Rubrik (keine API).
- Versehentlich eingecheckte Binärdatei und `.autosave`-Datei.

## [0.1] - 2015-03-03

- Alpha: Nachrichtenüberblick, Impressum, Datenschutz, Über, Kontakt.
