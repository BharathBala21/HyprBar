import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import Quickshell.Hyprland
// import Colors

PanelWindow {
    // 1. Invisible bar that forces windows down
    anchors.top: true
    anchors.left: true
    anchors.right: true
    implicitHeight: 30
    color: "transparent"
    exclusionMode: ExclusionMode.Exclusive

    RowLayout {
        anchors.fill: parent
        anchors.topMargin: 3
        anchors.leftMargin: 15
        anchors.rightMargin: 15

        // ================= LEFT CAPSULE: WORKSPACES =================
        Rectangle {
            Layout.alignment: Qt.AlignLeft
            Layout.fillHeight: true
            implicitWidth: workspaceRow.implicitWidth + 30
            color: "#1a1b26"
            // color: Colors.md3.background
                radius: 12

            RowLayout {
                id: workspaceRow
                anchors.centerIn: parent
                spacing: 8

                Repeater {
                    model: Hyprland.workspaces
                    Rectangle {
                        required property var modelData
                        property bool isActive: Hyprland.focusedWorkspace && Hyprland.focusedWorkspace.id === modelData.id

                        implicitWidth: isActive ? 28 : 12
                        implicitHeight: 12
                        radius: 6
                        color: isActive ? "#7aa2f7" : "#414868"
                    }
                }
            }
        }

        // Spacer to push them apart
        Item { Layout.fillWidth: true }

        // ================= RIGHT CAPSULE: CLOCK =================
        Rectangle {
            Layout.alignment: Qt.AlignRight
            Layout.fillHeight: true
            implicitWidth: clockText.implicitWidth + 30
            color: "#1a1b26"
            radius: 12

            Text {
                id: clockText
                anchors.centerIn: parent
                color: "#c0caf5"
                font.pixelSize: 14
                font.bold: true

                // Runs the 'date' command with format arguments (Hour:Minute AM/PM)
                Process {
                    id: dateUpdater
                    command: ["date", "+%I:%M %p"]
                    running: true

                    stdout: StdioCollector {
                        onStreamFinished: clockText.text = this.text.trim()
                    }
                }

                // Triggers the process to run again every 30 seconds
                Timer {
                    interval: 30000
                    running: true
                    repeat: true
                    onTriggered: dateUpdater.running = true
                }
            }
        }
    }
}