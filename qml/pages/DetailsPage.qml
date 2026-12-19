/*
  Copyright (C) 2015-2026 Nokius
  Licensed under the WTFPL, Version 2. See LICENSE for details.
*/

import QtQuick 2.0
import Sailfish.Silica 1.0
import "../js/api.js" as Api

// Full article: renders the api2u details document block by block.
Page {
    id: page
    allowedOrientations: Orientation.All

    property string url
    property var article: null
    property bool loading: false
    property string error: ""

    function load() {
        loading = true
        error = ""
        Api.getJson(url, function(data) {
            article = Api.toArticle(data)
            loading = false
        }, function(msg) {
            error = msg
            loading = false
        })
    }

    function openLink(link) {
        if (Api.isApiLink(link)) pageStack.push(Qt.resolvedUrl("DetailsPage.qml"), { url: link })
        else Qt.openUrlExternally(link)
    }

    function play(title, stream, image, audioOnly) {
        pageStack.push(Qt.resolvedUrl("MediaPlayerPage.qml"),
                       { title: title, source: stream, image: image, audioOnly: audioOnly })
    }

    Component.onCompleted: load()

    SilicaFlickable {
        id: flickable
        anchors.fill: parent
        contentHeight: column.height + Theme.paddingLarge

        PullDownMenu {
            busy: page.loading
            MenuItem {
                text: "Im Browser öffnen"
                visible: !!page.article && page.article.shareURL !== ""
                onClicked: Qt.openUrlExternally(page.article.shareURL)
            }
            MenuItem {
                text: "Link kopieren"
                visible: !!page.article && page.article.shareURL !== ""
                onClicked: Clipboard.text = page.article.shareURL
            }
            MenuItem {
                text: "Aktualisieren"
                onClicked: page.load()
            }
        }

        Column {
            id: column
            width: parent.width
            spacing: Theme.paddingMedium
            visible: !!page.article

            PageHeader { title: page.article ? page.article.topline : "" }

            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * x
                text: page.article ? page.article.title : ""
                font.pixelSize: Theme.fontSizeLarge
                font.bold: true
                color: Theme.highlightColor
                wrapMode: Text.Wrap
            }

            Label {
                x: Theme.horizontalPageMargin
                text: page.article ? page.article.date : ""
                font.pixelSize: Theme.fontSizeExtraSmall
                color: Theme.secondaryColor
            }

            CaptionedImage {
                visible: !!page.article && page.article.image !== ""
                source: page.article ? page.article.image : ""
                caption: page.article ? page.article.imageCopyright : ""
            }

            Repeater {
                model: page.article ? page.article.blocks : []
                delegate: Loader {
                    width: column.width
                    sourceComponent: {
                        switch (modelData.kind) {
                        case "text": return textBlock
                        case "headline": return headlineBlock
                        case "quote": return quoteBlock
                        case "box": return boxBlock
                        case "gallery": return galleryBlock
                        case "video":
                        case "audio": return mediaBlock
                        case "related": return relatedBlock
                        case "embed": return embedBlock
                        }
                        return null
                    }
                    onLoaded: item.block = modelData
                }
            }
        }

        ViewPlaceholder {
            enabled: !page.loading && !page.article
            text: page.error || "Artikel nicht verfügbar"
            hintText: "Zum Aktualisieren nach unten ziehen"
        }

        VerticalScrollDecorator {}
    }

    BusyIndicator {
        anchors.centerIn: parent
        size: BusyIndicatorSize.Large
        running: page.loading && !page.article
    }

    // ---- content blocks (see Api.toBlocks); each gets `block` set on load ----

    Component {
        id: textBlock
        Label {
            property var block
            leftPadding: Theme.horizontalPageMargin
            rightPadding: Theme.horizontalPageMargin
            text: block ? block.text : ""
            textFormat: Text.StyledText
            wrapMode: Text.Wrap
            linkColor: Theme.highlightColor
            onLinkActivated: page.openLink(link)
        }
    }

    Component {
        id: headlineBlock
        Label {
            property var block
            leftPadding: Theme.horizontalPageMargin
            rightPadding: Theme.horizontalPageMargin
            topPadding: Theme.paddingMedium
            text: block ? block.text : ""
            textFormat: Text.StyledText
            font.pixelSize: Theme.fontSizeMedium
            font.bold: true
            color: Theme.highlightColor
            wrapMode: Text.Wrap
        }
    }

    Component {
        id: quoteBlock
        Label {
            property var block
            leftPadding: 2 * Theme.horizontalPageMargin
            rightPadding: Theme.horizontalPageMargin
            text: block ? "„" + block.text + "“" : ""
            font.italic: true
            color: Theme.highlightColor
            wrapMode: Text.Wrap
        }
    }

    Component {
        id: boxBlock
        Item {
            property var block
            width: parent.width
            height: boxColumn.height + 2 * Theme.paddingMedium

            Rectangle {
                anchors.fill: parent
                color: Theme.rgba(Theme.highlightBackgroundColor, 0.1)
            }

            Column {
                id: boxColumn
                y: Theme.paddingMedium
                width: parent.width
                spacing: Theme.paddingSmall

                CaptionedImage {
                    visible: !!block && block.image !== ""
                    source: block ? block.image : ""
                }
                Label {
                    x: Theme.horizontalPageMargin
                    width: parent.width - 2 * x
                    visible: text !== ""
                    text: block ? block.subtitle : ""
                    font.pixelSize: Theme.fontSizeExtraSmall
                    color: Theme.secondaryHighlightColor
                    wrapMode: Text.Wrap
                }
                Label {
                    x: Theme.horizontalPageMargin
                    width: parent.width - 2 * x
                    visible: text !== ""
                    text: block ? block.title : ""
                    font.bold: true
                    wrapMode: Text.Wrap
                }
                Label {
                    x: Theme.horizontalPageMargin
                    width: parent.width - 2 * x
                    visible: text !== ""
                    text: block ? block.text : ""
                    textFormat: Text.StyledText
                    font.pixelSize: Theme.fontSizeSmall
                    color: Theme.secondaryColor
                    linkColor: Theme.highlightColor
                    wrapMode: Text.Wrap
                    onLinkActivated: page.openLink(link)
                }
                Label {
                    x: Theme.horizontalPageMargin
                    visible: text !== ""
                    text: block ? block.link : ""
                    textFormat: Text.StyledText
                    linkColor: Theme.highlightColor
                    onLinkActivated: page.openLink(link)
                }
            }
        }
    }

    Component {
        id: galleryBlock
        Column {
            property var block
            width: parent.width
            spacing: Theme.paddingSmall

            SlideshowView {
                id: slideshow
                width: parent.width
                height: width * 9 / 16
                itemWidth: width
                itemHeight: height
                model: block ? block.images : []
                delegate: Image {
                    width: slideshow.itemWidth
                    height: slideshow.itemHeight
                    source: modelData.url
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                }
            }

            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * x
                property var current: block && block.images.length ? block.images[slideshow.currentIndex] : null
                text: current ? (slideshow.currentIndex + 1) + "/" + block.images.length + " · "
                                + current.title + (current.copyright ? " (" + current.copyright + ")" : "") : ""
                font.pixelSize: Theme.fontSizeExtraSmall
                color: Theme.secondaryColor
                wrapMode: Text.Wrap
            }
        }
    }

    Component {
        id: mediaBlock
        BackgroundItem {
            property var block
            width: parent.width
            height: mediaColumn.height
            enabled: !!block && block.stream !== ""
            onClicked: page.play(block.title, block.stream, block.image, block.kind === "audio")

            Column {
                id: mediaColumn
                width: parent.width
                spacing: Theme.paddingSmall

                Image {
                    width: parent.width
                    height: width * 9 / 16
                    source: block ? block.image : ""
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true

                    Image {
                        anchors.centerIn: parent
                        source: "image://theme/icon-l-play"
                    }
                }
                Label {
                    x: Theme.horizontalPageMargin
                    width: parent.width - 2 * x
                    text: block ? (block.kind === "audio" ? "Audio: " : "Video: ") + block.title : ""
                    font.pixelSize: Theme.fontSizeSmall
                    color: Theme.highlightColor
                    wrapMode: Text.Wrap
                }
                Item { width: 1; height: Theme.paddingSmall }
            }
        }
    }

    Component {
        id: relatedBlock
        Column {
            property var block
            width: parent.width

            SectionHeader { text: "Mehr zum Thema" }

            Repeater {
                model: block ? block.items : []
                delegate: NewsDelegate { teaser: modelData; showImage: false
                bookmarked: Api.isBookmarked(modelData, app)
                onToggleBookmark: function(bookmarked) {
                    if (bookmarked) Api.saveBookmark(modelData, app)
                    else Api.removeBookmark(modelData, app)
                } }
            }
        }
    }

    Component {
        id: embedBlock
        Item {
            property var block
            height: embedButton.height + Theme.paddingMedium
            Button {
                id: embedButton
                anchors.horizontalCenter: parent.horizontalCenter
                text: "Interaktiven Inhalt öffnen"
                onClicked: Qt.openUrlExternally(parent.block.url)
            }
        }
    }
}
