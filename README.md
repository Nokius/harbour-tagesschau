# harbour-tagesschau

Inoffizielle, native tagesschau-App für **Sailfish OS** (QML/Silica).

## Funktionen

- Nachrichtenüberblick (Startseite) mit Cover-Anzeige der Top-Meldungen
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

## Nicht umgesetzt

- **Bilder**/**Kultur** aus der alten Version: die API bietet dafür keine Listen
  (Galerien werden in Artikeln angezeigt; „Kultur“ wurde durch „Wissen“ ersetzt).
- **Tracking-Pixel**: bewusst nicht umgesetzt.

## Dank

Coderus, ejjoman, faniel, M4rtinK, SK_works

## Lizenz

[WTFPL](LICENSE). Siehe auch [DISCLAIMER.md](DISCLAIMER.md).
