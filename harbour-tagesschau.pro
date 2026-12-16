# The name of your application. If changed, the QML main file, desktop file
# and icon names have to be renamed accordingly.
TARGET = harbour-tagesschau

CONFIG += sailfishapp

# Passed in by the .spec (qmake VERSION=...); fallback for Qt Creator builds.
isEmpty(VERSION): VERSION = 0.3.0
DEFINES += APP_VERSION=\\\"$$VERSION\\\"

SOURCES += src/harbour-tagesschau.cpp

DISTFILES += \
    qml/harbour-tagesschau.qml \
    qml/cover/*.qml \
    qml/pages/*.qml \
    qml/js/*.js \
    rpm/harbour-tagesschau.spec \
    harbour-tagesschau.desktop

SAILFISHAPP_ICONS = 86x86 108x108 128x128 172x172
