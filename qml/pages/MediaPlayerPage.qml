/*
  Copyright (C) 2015-2026 Nokius
  Licensed under the WTFPL, Version 2. See LICENSE for details.
*/

import QtQuick 2.0
import QtMultimedia 5.6
import Sailfish.Silica 1.0
import Nemo.KeepAlive 1.2

// Plays a single video or audio stream. Tap toggles play/pause.
Page {
    id: page

    property string title
    property string source
    property string image
    property bool audioOnly: false

    readonly property bool playing: player.playbackState === MediaPlayer.PlayingState
    // HLS livestreams report no duration
    readonly property bool seekable: player.seekable && player.duration > 0

    function formatTime(ms) {
        var s = Math.floor(ms / 1000)
        var m = Math.floor(s / 60)
        s = s % 60
        return m + ":" + (s < 10 ? "0" : "") + s
    }

    allowedOrientations: audioOnly ? Orientation.Portrait : Orientation.All
    showNavigationIndicator: !page.isLandscape || !page.playing

    MediaPlayer {
        id: player
        source: page.source
        autoPlay: true
    }

    DisplayBlanking {
        preventBlanking: page.playing && !page.audioOnly
    }

    Rectangle {
        anchors.fill: parent
        color: "black"
        visible: !page.audioOnly
    }

    Image {
        anchors.centerIn: parent
        width: parent.width
        height: width * 9 / 16
        visible: page.audioOnly || !player.hasVideo
        source: page.image
        fillMode: Image.PreserveAspectFit
    }

    VideoOutput {
        anchors.fill: parent
        source: player
        visible: !page.audioOnly
    }

    MouseArea {
        anchors.fill: parent
        onClicked: page.playing ? player.pause() : player.play()
    }

    PageHeader {
        title: page.title
        visible: page.isPortrait || !page.playing
    }

    BusyIndicator {
        anchors.centerIn: parent
        size: BusyIndicatorSize.Large
        running: player.status === MediaPlayer.Loading || player.status === MediaPlayer.Stalled
                 || player.status === MediaPlayer.Buffering
    }

    Label {
        anchors.centerIn: parent
        width: parent.width - 2 * Theme.horizontalPageMargin
        visible: player.error !== MediaPlayer.NoError
        text: "Wiedergabe nicht möglich:\n" + player.errorString
        wrapMode: Text.Wrap
        horizontalAlignment: Text.AlignHCenter
        color: Theme.highlightColor
    }

    Column {
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
        visible: page.isPortrait || !page.playing
        spacing: Theme.paddingSmall

        IconButton {
            anchors.horizontalCenter: parent.horizontalCenter
            icon.source: page.playing ? "image://theme/icon-l-pause" : "image://theme/icon-l-play"
            onClicked: page.playing ? player.pause() : player.play()
        }

        Slider {
            id: seekSlider
            width: parent.width
            visible: page.seekable
            minimumValue: 0
            maximumValue: Math.max(1, player.duration)
            valueText: page.formatTime(value) + " / " + page.formatTime(player.duration)
            onReleased: player.seek(value)
        }

        // Follow playback unless the user is dragging
        Binding {
            target: seekSlider
            property: "value"
            value: player.position
            when: !seekSlider.down
        }

        Item { width: 1; height: Theme.paddingLarge }
    }
}
