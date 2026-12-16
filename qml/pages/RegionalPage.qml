/*
  Copyright (C) 2015-2026 Nokius
  Licensed under the WTFPL, Version 2. See LICENSE for details.
*/

import QtQuick 2.0
import Sailfish.Silica 1.0
import "../js/api.js" as Api

Page {
    allowedOrientations: Orientation.All
    SilicaListView {
        anchors.fill: parent
        model: Api.REGIONS
        header: PageHeader { title: "Regional" }

        delegate: BackgroundItem {
            Label {
                x: Theme.horizontalPageMargin
                anchors.verticalCenter: parent.verticalCenter
                text: modelData
                color: parent.highlighted ? Theme.highlightColor : Theme.primaryColor
            }
            // api2u region ids are 1-based in alphabetical order of the states
            onClicked: pageStack.push(Qt.resolvedUrl("RessortPage.qml"),
                                      { title: modelData, url: Api.regionUrl(index + 1) })
        }

        VerticalScrollDecorator {}
    }
}
