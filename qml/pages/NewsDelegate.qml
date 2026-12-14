/*
  Copyright (C) 2015-2026 Nokius
  Licensed under the WTFPL, Version 2. See LICENSE for details.
*/

import QtQuick 2.0
import Sailfish.Silica 1.0

// One teaser (see Api.toTeaser). Expects `teaser` to be set by the view.
// Requires `pageStack` to be available in the parent context.
ListItem {
    id: item

    property var teaser
    property bool showImage: true
    property bool bookmarked: false

    function open() {
        if (teaser.type === "video" && teaser.stream) {
            if (typeof pageStack !== "undefined") {
                pageStack.push(Qt.resolvedUrl("MediaPlayerPage.qml"),
                               { title: teaser.title, source: teaser.stream, image: teaser.image })
            }
        } else if (teaser.type === "webview" || !teaser.details) {
            if (teaser.shareURL) Qt.openUrlExternally(teaser.shareURL)
        } else {
            if (typeof pageStack !== "undefined") {
                pageStack.push(Qt.resolvedUrl("DetailsPage.qml"), { url: teaser.details })
            }
        }
    }

    function toggleBookmark() {
        if (item.bookmarked) {
            Api.removeBookmark(item.teaser)
        } else {
            Api.saveBookmark(item.teaser)
        }
        item.bookmarked = !item.bookmarked
    }

    width: parent ? parent.width : 0
    contentHeight: column.height + Theme.paddingLarge
    onClicked: open()

    menu: ContextMenu {
        MenuItem {
            text: "Im Browser öffnen"
            visible: !!item.teaser.shareURL
            onClicked: Qt.openUrlExternally(item.teaser.shareURL)
        }
        MenuItem {
            text: "Link kopieren"
            visible: !!item.teaser.shareURL
            onClicked: Clipboard.text = item.teaser.shareURL
        }
        MenuItem {
            text: item.bookmarked ? "Von Favoriten entfernen" : "Zu Favoriten hinzufügen"
            iconSource: "image://theme/icon-m-favorite" + (item.bookmarked ? "-off" : "")
            onClicked: item.toggleBookmark()
        }
    }

    Component.onCompleted: {
        item.bookmarked = Api.isBookmarked(item.teaser)
    }

    Column {
        id: column
        width: parent.width
        spacing: Theme.paddingSmall

        Image {
            width: parent.width
            height: visible ? width * 9 / 16 : 0
            visible: item.showImage && item.teaser.image !== ""
            source: visible ? item.teaser.image : ""
            fillMode: Image.PreserveAspectCrop
            asynchronous: true

            Rectangle {
                anchors.fill: parent
                color: Theme.rgba(Theme.highlightBackgroundColor, 0.1)
                visible: parent.status !== Image.Ready
            }

            Image {
                anchors.centerIn: parent
                visible: item.teaser.type === "video"
                source: "image://theme/icon-l-play"
            }
        }

        Label {
            x: Theme.horizontalPageMargin
            width: parent.width - 2 * Theme.horizontalPageMargin
            visible: text !== ""
            text: (item.teaser.breakingNews ? "EILMELDUNG · " : "") + item.teaser.topline
            font.pixelSize: Theme.fontSizeExtraSmall
            color: item.teaser.breakingNews ? "#cc0000" : Theme.secondaryHighlightColor
            wrapMode: Text.Wrap
        }

        Label {
            x: Theme.horizontalPageMargin
            width: parent.width - 2 * Theme.horizontalPageMargin
            text: item.teaser.title
            font.bold: true
            color: item.highlighted ? Theme.highlightColor : Theme.primaryColor
            wrapMode: Text.Wrap
        }

        Label {
            x: Theme.horizontalPageMargin
            width: parent.width - 2 * Theme.horizontalPageMargin
            visible: text !== ""
            text: item.teaser.firstSentence
            font.pixelSize: Theme.fontSizeSmall
            color: item.highlighted ? Theme.secondaryHighlightColor : Theme.secondaryColor
            wrapMode: Text.Wrap
        }

        Label {
            x: Theme.horizontalPageMargin
            width: parent.width - 2 * Theme.horizontalPageMargin
            visible: text !== ""
            text: item.teaser.date
            font.pixelSize: Theme.fontSizeExtraSmall
            color: Theme.secondaryColor
        }
    }
}
