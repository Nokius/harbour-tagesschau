/*
  Copyright (C) 2015-2026 Nokius
  Licensed under the WTFPL, Version 2. See LICENSE for details.
*/

import QtQuick 2.0
import QtQuick.XmlListModel 2.0
import Sailfish.Silica 1.0

// Episodes of one podcast RSS feed.
Page {
    id: page
    allowedOrientations: Orientation.All

    property string title
    property string url

    XmlListModel {
        id: feed
        source: page.url
        query: "/rss/channel/item"
        XmlRole { name: "title"; query: "title/string()" }
        XmlRole { name: "description"; query: "description/string()" }
        XmlRole { name: "stream"; query: "enclosure/@url/string()" }
    }

    SilicaListView {
        id: listView
        anchors.fill: parent
        model: feed
        header: PageHeader { title: page.title }

        delegate: ListItem {
            contentHeight: column.height + 2 * Theme.paddingMedium
            onClicked: pageStack.push(Qt.resolvedUrl("MediaPlayerPage.qml"),
                                      { title: model.title, source: model.stream, audioOnly: true })

            Column {
                id: column
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * x
                anchors.verticalCenter: parent.verticalCenter

                Label {
                    width: parent.width
                    text: model.title
                    wrapMode: Text.Wrap
                    color: highlighted ? Theme.highlightColor : Theme.primaryColor
                }
                Label {
                    width: parent.width
                    text: model.description
                    font.pixelSize: Theme.fontSizeExtraSmall
                    color: Theme.secondaryColor
                    wrapMode: Text.Wrap
                    maximumLineCount: 3
                    truncationMode: TruncationMode.Elide
                }
            }
        }

        PullDownMenu {
            busy: feed.status === XmlListModel.Loading
            MenuItem {
                text: "Aktualisieren"
                onClicked: feed.reload()
            }
        }

        ViewPlaceholder {
            enabled: feed.status !== XmlListModel.Loading && listView.count === 0
            text: feed.status === XmlListModel.Error ? "Feed konnte nicht geladen werden" : "Keine Folgen"
        }

        VerticalScrollDecorator {}
    }

    BusyIndicator {
        anchors.centerIn: parent
        size: BusyIndicatorSize.Large
        running: feed.status === XmlListModel.Loading && listView.count === 0
    }
}
