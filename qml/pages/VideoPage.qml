/*
  Copyright (C) 2015-2026 Nokius
  Licensed under the WTFPL, Version 2. See LICENSE for details.
*/

import QtQuick 2.0
import Sailfish.Silica 1.0
import "../js/api.js" as Api

// Livestream and latest broadcasts (channels) followed by the latest videos.
Page {
    id: page
    allowedOrientations: Orientation.All

    property int pending: 0
    property string error: ""
    property var channels: []
    property var videos: []

    function rebuild() {
        videoModel.clear()
        var i
        for (i = 0; i < channels.length; i++) {
            channels[i].section = "Sendungen"
            videoModel.append(channels[i])
        }
        for (i = 0; i < videos.length; i++) {
            videos[i].section = "Videos"
            videoModel.append(videos[i])
        }
    }

    function load() {
        if (pending > 0) return
        pending = 2
        error = ""
        function done() { if (--pending === 0) rebuild() }
        function fail(msg) { error = msg; done() }
        Api.getJson(Api.channelsUrl(), function(data) {
            channels = Api.toTeasers(data.channels)
            done()
        }, fail)
        Api.getJson(Api.ressortUrl("video"), function(data) {
            videos = Api.toTeasers(data.news)
            done()
        }, fail)
    }

    Component.onCompleted: load()

    ListModel { id: videoModel }

    SilicaListView {
        id: listView
        anchors.fill: parent
        model: videoModel
        spacing: Theme.paddingMedium

        header: PageHeader { title: "Video" }
        section.property: "section"
        section.delegate: SectionHeader { text: section }

        delegate: NewsDelegate { teaser: model; bookmarked: Api.isBookmarked(model, app)
            onToggleBookmark: function(bookmarked) {
                if (bookmarked) Api.saveBookmark(model, app)
                else Api.removeBookmark(model, app)
            } }

        PullDownMenu {
            busy: page.pending > 0
            MenuItem {
                text: "Aktualisieren"
                onClicked: page.load()
            }
        }

        ViewPlaceholder {
            enabled: page.pending === 0 && listView.count === 0
            text: page.error || "Keine Videos"
        }

        VerticalScrollDecorator {}
    }

    BusyIndicator {
        anchors.centerIn: parent
        size: BusyIndicatorSize.Large
        running: page.pending > 0 && listView.count === 0
    }
}
