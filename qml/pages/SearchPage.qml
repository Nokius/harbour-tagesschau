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

    property string query: ""
    property bool loading: false
    property string error: ""
    property var results: []
    ListModel { id: resultsModel }

    function loadSearch() {
        if (!query || query.length < 2) {
            resultsModel.clear()
            return
        }
        loading = true
        error = ""
        Api.getJson(Api.searchUrl(query), function(data) {
            var items = Api.toSearchResults(data.searchResults || [])
            resultsModel.clear()
            for (var i = 0; i < items.length; i++) resultsModel.append(items[i])
            loading = false
        }, function(msg) {
            error = msg
            loading = false
        })
    }

    SilicaListView {
        id: listView
        anchors.fill: parent
        model: resultsModel
        spacing: Theme.paddingMedium

        header: PageHeader {
            title: "Suche"
            TextField {
                anchors {
                    left: parent.left
                    right: parent.right
                    leftMargin: Theme.horizontalPageMargin
                    rightMargin: Theme.horizontalPageMargin
                    top: parent.bottom
                    topMargin: Theme.paddingSmall
                }
                text: page.query
                placeholderText: "Suchbegriff eingeben (min. 2 Zeichen)"
                enterKeyAction: EnterKeyAction.Done
                enterKeyIcon: StandardIcon.Done
                enterKeyLabel: qsTr("Suchen")
                onAccepted: page.loadSearch()
                onTextEdited: page.loadSearch()
            }
        }

        delegate: NewsDelegate {
            teaser: model; bookmarked: Api.isBookmarked(model, app)
            showImage: true
            onToggleBookmark: function(bookmarked) {
                if (bookmarked) Api.saveBookmark(model, app)
                else Api.removeBookmark(model, app)
            }
        }

        PullDownMenu {
            MenuItem {
                text: "Über"
                onClicked: pageStack.push(Qt.resolvedUrl("AboutPage.qml"))
            }
            MenuItem {
                text: "Rubriken"
                onClicked: pageStack.push(Qt.resolvedUrl("MenuePage.qml"))
            }
        }

        ViewPlaceholder {
            enabled: !page.loading && listView.count === 0
            text: page.error || (query.length < 2 ? "Suche" : "Keine Ergebnisse")
            hintText: query.length < 2 ? "Geben Sie einen Suchbegriff ein" : "Versuchen Sie andere Suchbegriffe"
        }

        VerticalScrollDecorator {}
    }

    BusyIndicator {
        anchors.centerIn: parent
        size: BusyIndicatorSize.Large
        running: page.loading && listView.count === 0
    }

    Component.onCompleted: page.query = (typeof params !== "undefined" && params.query) || ""
}
