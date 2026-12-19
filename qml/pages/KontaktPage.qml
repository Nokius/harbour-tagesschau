/*
  Copyright (C) 2015-2026 Nokius
  Licensed under the WTFPL, Version 2. See LICENSE for details.
*/

import QtQuick 2.0
import Sailfish.Silica 1.0

Page {
    id: page
    allowedOrientations: Orientation.All

    Column {
        width: page.width
        spacing: Theme.paddingLarge

        PageHeader { title: "Kontakt" }

        Label {
            x: Theme.horizontalPageMargin
            width: parent.width - 2 * x
            wrapMode: Text.Wrap
            text: "Hier können Sie Kontakt mit der tagesschau-Redaktion aufnehmen, "
                  + "z. B. um zu berichten, was Sie gesehen oder erlebt haben."
            color: Theme.secondaryHighlightColor
        }

        Button {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "Kontaktseite öffnen"
            onClicked: Qt.openUrlExternally("https://www.tagesschau.de/kontakt")
        }

        Label {
            x: Theme.horizontalPageMargin
            width: parent.width - 2 * x
            wrapMode: Text.Wrap
            font.pixelSize: Theme.fontSizeExtraSmall
            text: "Fragen zu dieser App bitte über GitHub stellen, nicht an die Redaktion."
            color: Theme.secondaryColor
        }
    }
}
