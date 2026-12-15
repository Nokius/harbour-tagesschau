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

    SilicaListView {
        id: listView
        anchors.fill: parent
        model: Api.loadBookmarks()
        spacing: Theme.paddingMedium

        header: PageHeader { title: "Favoriten" }

        PullDownMenu {
            MenuItem {
                text: "Alle entfernen"
                onClicked: {
                    Api.clearBookmarks()
                    listView.model = Api.loadBookmarks()
                }
            }
            MenuItem {
                text: "Rubriken"
                onClicked: pageStack.push(Qt.resolvedUrl("MenuePage.qml"))
            }
        }

        delegate: NewsDelegate { teaser: modelData
            onToggleBookmark: function(bookmarked) {
                if (bookmarked) Api.saveBookmark(modelData)
                else { Api.removeBookmark(modelData); listView.model = Api.loadBookmarks() }
            } }

        ViewPlaceholder {
            enabled: listView.count === 0
            text: "Keine Favoriten"
            hintText: "Über das Menü eines Artikels als Favorit markieren"
        }

        VerticalScrollDecorator {}
    }
}
