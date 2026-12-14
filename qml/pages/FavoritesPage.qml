import QtQuick 2.0
import Sailfish.Silica 1.0
import "../js/api.js" as Api

Page {
    id: page

    SilicaListView {
        id: listView
        anchors.fill: parent
        model: Api.loadBookmarks(page)

        header: PageHeader {
            title: "Favoriten"
        }

        PullDownMenu {
            MenuItem {
                text: "Alle entfernen"
                onClicked: {
                    localStorage.removeItem("bookmarks")
                    listView.model = []
                }
            }
        }

        delegate: NewsDelegate {
            teaser: modelData
            menu: ContextMenu {
                MenuItem {
                    text: "Von Favoriten entfernen"
                    onClicked: {
                        Api.removeBookmark(modelData, page)
                        listView.model = Api.loadBookmarks(page)
                    }
                }
            }
        }

        ViewPlaceholder {
            enabled: listView.count === 0
            text: "Keine Favoriten"
        }
    }
}
