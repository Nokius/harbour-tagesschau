/*
  Copyright (C) 2015-2026 Nokius
  Licensed under the WTFPL, Version 2. See LICENSE for details.
*/

import QtQuick 2.0
import Sailfish.Silica 1.0
import "../js/api.js" as Api

// Bookmarks live in api.js (in-memory for now), so this page only reflects them.
Page {
    id: page
    allowedOrientations: Orientation.All

    SilicaListView {
        id: listView
        anchors.fill: parent
        model: Api.loadBookmarks(app)
        spacing: Theme.paddingMedium

        header: PageHeader { title: "Favoriten" }

        PullDownMenu {
            MenuItem {
                text: "Alle entfernen"
                onClicked: {
                    Api.clearBookmarks(app)
                    listView.model = Api.loadBookmarks(app)
                }
            }
            MenuItem {
                text: "Rubriken"
                onClicked: pageStack.push(Qt.resolvedUrl("MenuePage.qml"))
            }
        }

        delegate: NewsDelegate { teaser: modelData; bookmarked: Api.isBookmarked(modelData, app)
            onToggleBookmark: function(bookmarked) {
                if (bookmarked) Api.saveBookmark(modelData, app)
                else { Api.removeBookmark(modelData, app); listView.model = Api.loadBookmarks(app) }
            } }

        ViewPlaceholder {
            enabled: listView.count === 0
            text: "Keine Favoriten"
            hintText: "Über das Menü eines Artikels als Favorit markieren"
        }

        VerticalScrollDecorator {}
    }
}
