/*
  Copyright (C) 2015-2026 Nokius
  Licensed under the WTFPL, Version 2. See LICENSE for details.
*/

import QtQuick 2.0
import Sailfish.Silica 1.0

CoverBackground {
    Image {
        anchors.centerIn: parent
        width: parent.width * 0.8
        fillMode: Image.PreserveAspectFit
        source: "images/cover.png"
        opacity: 0.15
    }

    Column {
        anchors {
            left: parent.left; right: parent.right; top: parent.top
            margins: Theme.paddingLarge
        }
        spacing: Theme.paddingMedium

        Label {
            text: "tagesschau"
            font.pixelSize: Theme.fontSizeSmall
            color: Theme.highlightColor
        }

        Repeater {
            model: app.homeNews.length > 0 ? app.homeNews.slice(0, 3) : []
            Label {
                width: parent.width
                text: modelData.title
                font.pixelSize: Theme.fontSizeExtraSmall
                wrapMode: Text.Wrap
                maximumLineCount: 3
                truncationMode: TruncationMode.Fade
            }
        }
    }

    BusyIndicator {
        anchors.centerIn: parent
        size: BusyIndicatorSize.Medium
        running: app.homeLoading
    }

    CoverActionList {
        CoverAction {
            iconSource: "image://theme/icon-cover-refresh"
            onTriggered: app.loadHome()
        }
    }
}
