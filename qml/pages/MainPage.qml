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

    SilicaListView {
        id: listView
        anchors.fill: parent
        model: app.homeNews
        spacing: Theme.paddingMedium

        header: Column {
            PageHeader { title: "Nachrichtenüberblick" }
            Repeater {
                model: app.breakingNews
                Item {
                    width: parent ? parent.width : 0
                    height: Theme.paddingLarge * 2.4
                    Rectangle {
                        anchors.fill: parent
                        color: Theme.rgba(Theme.highlightColor, 0.85)
                    }
                    Label {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.right: bannerIcon.right
                        anchors.margins: Theme.paddingMedium
                        text: "EILMELDUNG  " + modelData.title
                        color: Theme.primaryColor
                        font.bold: true
                        elide: Text.ElideRight
                    }
                    Image {
                        id: bannerIcon
                        anchors.right: parent.right
                        anchors.rightMargin: Theme.paddingLarge
                        anchors.verticalCenter: parent.verticalCenter
                        source: "image://theme/icon-m-alert"
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            if (modelData.details)
                                pageStack.push(Qt.resolvedUrl("DetailsPage.qml"), { url: modelData.details })
                        }
                    }
                }
            }
        }

        delegate: NewsDelegate { teaser: modelData; bookmarked: Api.isBookmarked(modelData, app)
            onToggleBookmark: function(bookmarked) {
                if (bookmarked) Api.saveBookmark(modelData, app)
                else Api.removeBookmark(modelData, app)
            } }

        PullDownMenu {
            busy: app.homeLoading
            MenuItem {
                text: "Favoriten"
                iconSource: "image://theme/icon-m-favorite"
                onClicked: pageStack.push(Qt.resolvedUrl("FavoritesPage.qml"))
            }
            MenuItem {
                text: "Über"
                onClicked: pageStack.push(Qt.resolvedUrl("AboutPage.qml"))
            }
            MenuItem {
                text: "Rubriken"
                onClicked: pageStack.push(Qt.resolvedUrl("MenuePage.qml"))
            }
            MenuItem {
                text: "Aktualisieren"
                onClicked: app.loadHome()
            }
        }

        ViewPlaceholder {
            enabled: !app.homeLoading && listView.count === 0
            text: app.homeError || "Keine Meldungen"
            hintText: "Zum Aktualisieren nach unten ziehen"
        }

        VerticalScrollDecorator {}
    }

    BusyIndicator {
        anchors.centerIn: parent
        size: BusyIndicatorSize.Large
        running: app.homeLoading && listView.count === 0
    }
}
