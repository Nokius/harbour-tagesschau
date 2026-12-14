/*
  Copyright (C) 2015-2026 Nokius
  Licensed under the WTFPL, Version 2. See LICENSE for details.
*/

import QtQuick 2.0
import Sailfish.Silica 1.0

// 16:9 image with an optional caption (e.g. copyright) below.
Column {
    property alias source: image.source
    property string caption

    width: parent ? parent.width : 0
    spacing: Theme.paddingSmall

    Image {
        id: image
        width: parent.width
        height: width * 9 / 16
        fillMode: Image.PreserveAspectCrop
        asynchronous: true

        Rectangle {
            anchors.fill: parent
            color: Theme.rgba(Theme.highlightBackgroundColor, 0.1)
            visible: image.status !== Image.Ready
        }
    }

    Label {
        x: Theme.horizontalPageMargin
        width: parent.width - 2 * x
        visible: text !== ""
        text: caption
        font.pixelSize: Theme.fontSizeTiny
        color: Theme.secondaryColor
        wrapMode: Text.Wrap
    }
}
