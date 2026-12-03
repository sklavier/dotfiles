import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Window
import Qt.labs.folderlistmodel

Window {
    id: root

    width: 200
    height: Math.min(900, Screen.height - 40)
    x: 24
    y: (Screen.height - height) / 2
    minimumWidth: 0
    minimumHeight: 0
    visible: panelOpen
    color: "transparent"
    flags: Qt.Tool | Qt.FramelessWindowHint | Qt.WindowDoesNotAcceptFocus
    title: "Wallpapers"

    property bool panelOpen: false
    property color accent: "#65c9b8"
    property color accentAlt: "#e7ad68"
    property color textColor: "#eff3f7"
    property color mutedColor: "#94a3b1"
    property color backgroundColor: "#10151b"
    property color surfaceColor: "#18212a"
    property color borderColor: "#303a44"
    property bool applying: false
    property string currentWallpaper: ""

    Timer {
        id: closeTimer
        interval: 120
        onTriggered: root.panelOpen = false
    }

    HoverHandler {
        onHoveredChanged: {
            if (hovered)
                closeTimer.stop()
            else if (root.panelOpen)
                closeTimer.start()
        }
    }

    PanelWindow {
        id: edgeSensor
        anchors {
            left: true
            top: true
            bottom: true
        }
        implicitWidth: 3
        exclusiveZone: 0
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        color: "transparent"

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.NoButton
            onEntered: {
                closeTimer.stop()
                root.panelOpen = true
            }
        }
    }

    PanelWindow {
        id: notificationEdgeSensor
        anchors {
            right: true
            top: true
            bottom: true
        }
        implicitWidth: 3
        margins {
            top: Screen.height * 0.3
            bottom: Screen.height * 0.3
        }
        exclusiveZone: 0
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        color: "transparent"

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.NoButton
            onEntered: swayncToggle.running = true
        }
    }

    Process {
        id: swayncToggle
        command: ["swaync-client", "-t"]
    }

    IpcHandler {
        target: "wallpaperSelector"

        function toggle() {
            closeTimer.stop()
            root.panelOpen = !root.panelOpen
        }
    }

    FolderListModel {
        id: wallpaperModel
        folder: "file:///home/skl4vier/Imágenes/Wallpapers"
        nameFilters: ["*.png", "*.jpg", "*.jpeg", "*.webp", "*.PNG", "*.JPG", "*.JPEG", "*.WEBP"]
        showDirs: false
        showFiles: true
        sortField: FolderListModel.Name
    }

    Process {
        id: paletteProcess
        command: ["cat", "/home/skl4vier/.cache/wallpaper-theme/palette.json"]
        stdout: StdioCollector {
            id: paletteOutput
        }

        onExited: function(exitCode, exitStatus) {
            if (exitCode !== 0)
                return
            try {
                const palette = JSON.parse(paletteOutput.text)
                root.accent = palette.accent
                root.accentAlt = palette.accent_alt
                root.textColor = palette.text
                root.mutedColor = palette.dim
                root.backgroundColor = palette.background
                root.surfaceColor = palette.surface
                root.borderColor = palette.border
                root.currentWallpaper = palette.wallpaper
            } catch (error) {
            }
        }
    }

    Process {
        id: themeProcess
        stdout: StdioCollector {
            id: processOutput
        }
        command: []

        onExited: function(exitCode, exitStatus) {
            root.applying = false
            if (exitCode !== 0)
                return

            try {
                const palette = JSON.parse(processOutput.text)
                root.accent = palette.accent
                root.accentAlt = palette.accent_alt
                root.textColor = palette.text
                root.mutedColor = palette.dim
                root.backgroundColor = palette.background
                root.surfaceColor = palette.surface
                root.borderColor = palette.border
                root.currentWallpaper = palette.wallpaper
            } catch (error) {
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: 10
        color: root.backgroundColor
        clip: true

        Rectangle {
            id: topAccentBar
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            height: 3
            color: root.accent

            SequentialAnimation on opacity {
                running: root.applying
                loops: Animation.Infinite
                alwaysRunToEnd: true
                NumberAnimation { to: 0.35; duration: 420; easing.type: Easing.InOutQuad }
                NumberAnimation { to: 1.0; duration: 420; easing.type: Easing.InOutQuad }
            }
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 14
            anchors.topMargin: 16
            spacing: 12

            GridView {
                id: wallpaperGrid
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                model: wallpaperModel
                cellWidth: width
                cellHeight: 108
                boundsBehavior: Flickable.StopAtBounds
                ScrollBar.vertical: ScrollBar {
                    policy: ScrollBar.AsNeeded
                }

                delegate: Item {
                    property int wallpaperIndex: index
                    property string wallpaperPath: wallpaperModel.get(wallpaperIndex, "filePath")
                    width: wallpaperGrid.cellWidth
                    height: wallpaperGrid.cellHeight

                    Rectangle {
                        id: tile
                        anchors.fill: parent
                        anchors.margins: 5
                        radius: 8
                        color: root.surfaceColor
                        clip: true

                        Behavior on scale { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
                        scale: hoverArea.containsMouse ? 1.02 : 1

                        Image {
                            anchors.fill: parent
                            source: wallpaperPath
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            cache: true
                        }

                        Rectangle {
                            visible: root.currentWallpaper === wallpaperPath
                            anchors.right: parent.right
                            anchors.bottom: parent.bottom
                            anchors.margins: 8
                            width: 10
                            height: 10
                            radius: 5
                            color: root.accentAlt
                            border.width: 1.5
                            border.color: root.backgroundColor
                        }

                        MouseArea {
                            id: hoverArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (root.applying)
                                    return
                                root.applying = true
                                themeProcess.command = ["python3", "/home/skl4vier/.config/scripts/wallpaper_theme.py", wallpaperPath]
                                themeProcess.running = true
                            }
                        }

                        Rectangle {
                            anchors.fill: parent
                            radius: 8
                            color: "transparent"
                            border.width: 2
                            border.color: root.currentWallpaper === wallpaperPath
                                ? root.accentAlt
                                : (hoverArea.containsMouse ? root.accent : root.borderColor)

                            Behavior on border.color { ColorAnimation { duration: 150 } }
                        }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 1
                color: root.borderColor
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 6

                Repeater {
                    model: [
                        root.backgroundColor,
                        root.surfaceColor,
                        root.borderColor,
                        root.accent,
                        root.accentAlt
                    ]
                    delegate: Rectangle {
                        required property color modelData
                        Layout.fillWidth: true
                        Layout.preferredHeight: 16
                        radius: 5
                        color: modelData
                        border.width: 1
                        border.color: Qt.alpha(root.textColor, 0.2)

                        Behavior on color { ColorAnimation { duration: 220 } }
                    }
                }
            }
        }
    }

    Shortcut {
        sequence: "Escape"
        onActivated: root.panelOpen = false
    }

    Component.onCompleted: paletteProcess.running = true
}
