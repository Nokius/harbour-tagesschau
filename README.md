# harbour-tagesschau

Inoffizielle, native tagesschau-App für **Sailfish OS** (QML/Silica).

## Funktionen

- Nachrichtenüberblick (Startseite) mit Cover-Anzeige der Top-Meldungen
  und roten „Eilmeldung“-Bannern
- Favoriten: Lesezeichen für Meldungen, über Neustarts hinweg gespeichert
  (Menü auf der Startseite)
- Rubriken: Inland, Ausland, Wirtschaft, Wissen, Wetter – mit „Ältere Meldungen laden“
- Regionalnachrichten für alle 16 Bundesländer
- Artikelansicht: Text, Zwischenüberschriften, Zitate, Infoboxen, Bildergalerien,
  eingebettete Videos/Audios, „Mehr zum Thema“
- Video: Livestream tagesschau24, aktuelle Sendungen und Videos
- Audio: Podcasts (tagesschau in 100 Sekunden, tagesschau 20 Uhr, tagesthemen)
- Teilen: Im Browser öffnen, Link kopieren

## Datenquelle

Öffentliche tagesschau-API `https://www.tagesschau.de/api2u/`
([Doku](https://tagesschau.api.bund.dev/)) sowie die offiziellen Podcast-Feeds.
Die alte API (`/api/…`), auf der Version 0.1 basierte, existiert nicht mehr.

## Bauen

Benötigt das [Sailfish SDK](https://docs.sailfishos.org/Tools/Sailfish_SDK/):

```bash
sfdk config target=SailfishOS-<version>-aarch64
sfdk build
```

Laufzeitabhängigkeiten: QtMultimedia, XmlListModel, Nemo KeepAlive (siehe `rpm/*.spec`).

## Standards (Sailfish OS / Harbour)

- Saubere, nicht versionierte `Requires:`; alle QML-Imports sind auf der Harbour-Allowlist.
- Alle Seiten setzen `allowedOrientations: Orientation.All`; Listen haben `PageHeader` und `VerticalScrollDecorator`.
- Keine hartkodierten Farben oder Pixelgrößen – durchgängig `Theme.*` (licht/dunkel-konform).
- Alle vier Icon-Größen (86/108/128/172 px) vorhanden. Hinweis: 108/128/172 wurden aus der
  86-px-Grafik hochgerechnet (biliner) und funktionieren, sehen aber bei großen Größen etwas
  weicher aus; ein natives SVG/Vektor-Icon ist die saubere Lösung.
- `WTFPL` ist im rpmlint-Allowlist der Sailfish-Pakete enthalten.

## Nicht umgesetzt

- **Bilder**/**Kultur** aus der alten Version: die API bietet dafür keine Listen
  (Galerien werden in Artikeln angezeigt; „Kultur“ wurde durch „Wissen“ ersetzt).
- **Tracking-Pixel**: bewusst nicht umgesetzt.

## Dank

Coderus, ejjoman, faniel, M4rtinK, SK_works

## Lizenz

[WTFPL](LICENSE). Siehe auch [DISCLAIMER.md](DISCLAIMER.md).
