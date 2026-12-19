/*
  Copyright (C) 2015-2026 Nokius
  Licensed under the WTFPL, Version 2. See LICENSE for details.
*/

import QtQuick 2.0
import Sailfish.Silica 1.0
import "pages"
import "js/api.js" as Api

ApplicationWindow {
    id: app

    // Homepage teasers are kept app-wide so MainPage and the cover share them.
    property var homeNews: []
    property var breakingNews: []
    property bool homeLoading: false
    property string homeError: ""
    // Shared slot for the single bookmark QSettings instance; api.js
    // (bookmarkSettings) populates it lazily on first use.
    property var bookmarkStore: null

    function loadHome() {
        homeLoading = true
        homeError = ""
        Api.getJson(Api.homepageUrl(), function(data) {
            homeNews = Api.toTeasers(data.news)
            var breaking = []
            for (var i = 0; i < homeNews.length; i++)
                if (homeNews[i].breakingNews) breaking.push(homeNews[i])
            breakingNews = breaking
            homeLoading = false
        }, function(msg) {
            homeError = msg
            homeLoading = false
        })
    }

    Component.onCompleted: loadHome()

    initialPage: Component { MainPage { } }
    cover: Qt.resolvedUrl("cover/CoverPage.qml")
    allowedOrientations: defaultAllowedOrientations
}
