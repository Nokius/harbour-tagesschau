/*
  Copyright (C) 2015-2026 Nokius
  Licensed under the WTFPL, Version 2. See LICENSE for details.
*/

import QtQuick 2.0
import Sailfish.Silica 1.0
import "../js/api.js" as Api

// The api2u has no audio listing; the official podcast feeds are used instead.
Page {
    allowedOrientations: Orientation.All
    SilicaListView {
        anchors.fill: parent
        model: Api.PODCASTS
        header: PageHeader { title: "Audio" }

        delegate: BackgroundItem {
            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * x
                anchors.verticalCenter: parent.verticalCenter
                text: modelData.name
                truncationMode: TruncationMode.Fade
                color: parent.highlighted ? Theme.highlightColor : Theme.primaryColor
            }
            onClicked: pageStack.push(Qt.resolvedUrl("PodcastPage.qml"),
                                      { title: modelData.name, url: modelData.url })
        }

        VerticalScrollDecorator {}
    }
}
