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

    // Re-read the bookmark store. The list model is a snapshot, so every
    // change (toggle, clear, page re-activated) has to rebuild it.
    function refresh() {
        listView.model = Api.loadBookmarks(app)
    }

    onStatusChanged: {
        if (status === PageStatus.Active) refresh()
    }

    SilicaListView {
        id: listView
        anchors.fill: parent
        spacing: Theme.paddingMedium

        header: PageHeader { title: "Favoriten" }

        PullDownMenu {
            MenuItem {
                text: "Alle entfernen"
                onClicked: {
                    Api.clearBookmarks(app)
                    refresh()
                }
            }
            MenuItem {
                text: "Rubriken"
                onClicked: pageStack.push(Qt.resolvedUrl("MenuePage.qml"))
            }
        }

        delegate: NewsDelegate {
            teaser: modelData
            bookmarked: Api.isBookmarked(modelData, app)
            onToggleBookmark: function(bookmarked) {
                if (bookmarked) Api.saveBookmark(modelData, app)
                else Api.removeBookmark(modelData, app)
                refresh()
            }
        }

        ViewPlaceholder {
            enabled: listView.count === 0
            text: "Keine Favoriten"
            hintText: "Artikel in der Liste berühren und halten, dann Favoritensymbol wählen"
        }

        VerticalScrollDecorator {}
    }
}
