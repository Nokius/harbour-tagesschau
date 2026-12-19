/*
  Copyright (C) 2015-2026 Nokius
  Licensed under the WTFPL, Version 2. See LICENSE for details.
*/

import QtQuick 2.0
import Sailfish.Silica 1.0

Page {
    id: page
    allowedOrientations: Orientation.All

    SilicaFlickable {
        id: flickable
        anchors.fill: parent
        contentHeight: column.height + Theme.paddingLarge

        Column {
            id: column
            width: page.width
            spacing: Theme.paddingMedium

            PageHeader { title: "Über" }

            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * x
                text: "Tagesschau für Sailfish OS\nVersion " + Qt.application.version
                color: Theme.highlightColor
                wrapMode: Text.Wrap
            }

            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * x
                text: "Inoffizielle App. Nicht verbunden mit ARD-aktuell oder tagesschau.de. "
                      + "Alle Inhalte stammen von der öffentlichen tagesschau-API; "
                      + "die Rechte daran liegen bei der ARD bzw. den jeweiligen Urhebern."
                font.pixelSize: Theme.fontSizeSmall
                color: Theme.secondaryHighlightColor
                wrapMode: Text.Wrap
            }

            ButtonLayout {
                Button {
                    text: "Impressum tagesschau.de"
                    onClicked: Qt.openUrlExternally("https://www.tagesschau.de/impressum")
                }
                Button {
                    text: "Datenschutz tagesschau.de"
                    onClicked: Qt.openUrlExternally("https://www.tagesschau.de/kontakt_und_hilfe/datenschutz")
                }
            }

            SectionHeader { text: "Dank" }
            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * x
                text: "Besten Dank an Coderus, ejjoman, faniel, M4rtinK und SK_works für ihre Hilfe."
                font.pixelSize: Theme.fontSizeSmall
                color: Theme.highlightColor
                wrapMode: Text.Wrap
            }

            SectionHeader { text: "Lizenz & Quelltext" }
            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * x
                text: "Veröffentlicht unter der WTFPL. Icons von The Noun Project."
                font.pixelSize: Theme.fontSizeSmall
                color: Theme.highlightColor
                wrapMode: Text.Wrap
            }
            ButtonLayout {
                Button {
                    text: "Quelltext auf GitHub"
                    onClicked: Qt.openUrlExternally("https://github.com/Nokius/harbour-tagesschau")
                }
                Button {
                    text: "WTFPL"
                    onClicked: Qt.openUrlExternally("http://www.wtfpl.net/")
                }
            }
        }

        VerticalScrollDecorator {}
    }
}
