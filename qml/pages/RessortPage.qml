/*
  Copyright (C) 2015-2026 Nokius
  Licensed under the WTFPL, Version 2. See LICENSE for details.
*/

import QtQuick 2.0
import Sailfish.Silica 1.0
import "../js/api.js" as Api

// Generic news list for any api2u "news" URL (ressort, region, videos).
Page {
    id: page
    allowedOrientations: Orientation.All

    property string title
    property string url
    property string nextPage: ""
    property bool loading: false
    property string error: ""
    ListModel { id: newsModel }

    function load(more) {
        var target = more ? nextPage : url
        if (!target || loading) return
        loading = true
        error = ""
        Api.getJson(target, function(data) {
            var items = Api.toTeasers(data.news)
            if (!more) newsModel.clear()
            for (var i = 0; i < items.length; i++) newsModel.append(items[i])
            nextPage = data.nextPage || ""
            loading = false
        }, function(msg) {
            error = msg
            loading = false
        })
    }

    Component.onCompleted: load(false)

    SilicaListView {
        id: listView
        anchors.fill: parent
        model: newsModel
        spacing: Theme.paddingMedium

        header: PageHeader { title: page.title }

        delegate: NewsDelegate { teaser: model; bookmarked: Api.isBookmarked(model, app)
            onToggleBookmark: function(bookmarked) {
                if (bookmarked) Api.saveBookmark(model, app)
                else Api.removeBookmark(model, app)
            } }

        PullDownMenu {
            busy: page.loading
            MenuItem {
                text: "Aktualisieren"
                onClicked: page.load(false)
            }
        }

        PushUpMenu {
            visible: page.nextPage !== ""
            busy: page.loading
            MenuItem {
                text: "Ältere Meldungen laden"
                onClicked: page.load(true)
            }
        }

        ViewPlaceholder {
            enabled: !page.loading && listView.count === 0
            text: page.error || "Keine Meldungen"
            hintText: "Zum Aktualisieren nach unten ziehen"
        }

        VerticalScrollDecorator {}
    }

    BusyIndicator {
        anchors.centerIn: parent
        size: BusyIndicatorSize.Large
        running: page.loading && listView.count === 0
    }
}
