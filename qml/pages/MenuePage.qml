/*
  Copyright (C) 2015-2026 Nokius
  Licensed under the WTFPL, Version 2. See LICENSE for details.
*/

import QtQuick 2.0
import Sailfish.Silica 1.0
import "../js/api.js" as Api

Page {
    id: page
    allowedOrientations: Orientation.All

    // ressort: api2u ressort key, target: QML page, link: external web page
    ListModel {
        id: menuModel
        ListElement { name: "Inland";     icon: "images/inland.svg";     ressort: "inland";     target: "";                 link: "" }
        ListElement { name: "Ausland";    icon: "images/ausland.svg";    ressort: "ausland";    target: "";                 link: "" }
        ListElement { name: "Wirtschaft"; icon: "images/wirtschaft.svg"; ressort: "wirtschaft"; target: "";                 link: "" }
        ListElement { name: "Regional";   icon: "images/regional.svg";   ressort: "";           target: "RegionalPage.qml"; link: "" }
        ListElement { name: "Wetter";     icon: "images/wetter.svg";     ressort: "wetter";     target: "";                 link: "" }
        ListElement { name: "Wissen";     icon: "images/kultur.svg";     ressort: "wissen";     target: "";                 link: "" }
        ListElement { name: "Video";      icon: "images/video.svg";      ressort: "";           target: "VideoPage.qml";    link: "" }
        ListElement { name: "Audio";      icon: "images/audio.svg";      ressort: "";           target: "AudioPage.qml";    link: "" }
        ListElement { name: "Suche";      icon: "images/suche.svg";      ressort: "";           target: "SearchPage.qml"; link: "" }
        ListElement { name: "Impressum";  icon: "images/impressum.svg";  ressort: "";           target: "";                 link: "https://www.tagesschau.de/impressum" }
        ListElement { name: "Über";       icon: "images/ueber.svg";      ressort: "";           target: "AboutPage.qml";    link: "" }
        ListElement { name: "Kontakt";    icon: "images/kontakt.svg";    ressort: "";           target: "KontaktPage.qml";  link: "" }
    }

    SilicaGridView {
        id: grid
        anchors.fill: parent
        model: menuModel
        cellWidth: width / (page.isPortrait ? 3 : 5)
        cellHeight: cellWidth

        header: PageHeader { title: "Rubriken" }

        delegate: BackgroundItem {
            width: grid.cellWidth
            height: grid.cellHeight

            onClicked: {
                if (ressort !== "") {
                    pageStack.push(Qt.resolvedUrl("RessortPage.qml"),
                                   { title: name, url: Api.ressortUrl(ressort) })
                } else if (target !== "") {
                    pageStack.push(Qt.resolvedUrl(target))
                } else if (link !== "") {
                    Qt.openUrlExternally(link)
                }
            }

            HighlightImage {
                id: icon
                anchors {
                    horizontalCenter: parent.horizontalCenter
                    bottom: parent.verticalCenter
                }
                width: Theme.iconSizeLarge
                height: Theme.iconSizeLarge
                sourceSize.width: width
                sourceSize.height: height
                fillMode: Image.PreserveAspectFit
                source: model.icon
                color: Theme.primaryColor
                highlighted: parent.highlighted
            }

            Label {
                anchors {
                    top: icon.bottom
                    topMargin: Theme.paddingSmall
                    horizontalCenter: parent.horizontalCenter
                }
                text: name
                font.pixelSize: Theme.fontSizeSmall
                color: parent.highlighted ? Theme.highlightColor : Theme.primaryColor
            }
        }

        VerticalScrollDecorator {}
    }
}
