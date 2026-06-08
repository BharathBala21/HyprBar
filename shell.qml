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

        // ================= RIGHT CAPSULE: BATTERY + VOLUME =================
        Rectangle {
            Layout.alignment: Qt.AlignRight
            Layout.fillHeight: true
            implicitWidth: systemStatusRow.implicitWidth + 30
            color: "#1a1b26"
            radius: 12

            RowLayout {
                id: systemStatusRow
                anchors.centerIn: parent
                spacing: 12

                RowLayout {
                    spacing: 0

                    Text {
                        id: wifiIcon
                        color: "#e0af68"
                        font.family: "AtkynsonMono Nerd Font"
                        font.pixelSize: 18
                        font.bold: true
                        text: "󰤨"

                        function updateWifi(output) {
                            const lines = output.trim().split(/\n/);
                            let signal = -1;

                            for (const line of lines) {
                                const parts = line.split(":");
                                if (parts[0] === "yes") {
                                    signal = parseInt(parts[1], 10);
                                    break;
                                }
                            }

                            if (Number.isNaN(signal) || signal < 0) {
                                wifiIcon.text = "󰤯";
                            } else if (signal < 30) {
                                wifiIcon.text = "󰤟";
                            } else if (signal < 55) {
                                wifiIcon.text = "󰤢";
                            } else if (signal < 80) {
                                wifiIcon.text = "󰤥";
                            } else {
                                wifiIcon.text = "󰤨";
                            }
                        }

                        Process {
                            id: wifiUpdater
                            command: ["nmcli", "-t", "-f", "ACTIVE,SIGNAL", "dev", "wifi"]
                            running: true

                            stdout: StdioCollector {
                                onStreamFinished: wifiIcon.updateWifi(this.text)
                            }
                        }

                        Timer {
                            interval: 5000
                            running: true
                            repeat: true
                            onTriggered: wifiUpdater.running = true
                        }
                    }
                }

                RowLayout {
                    spacing: 0

                    Text {
                        id: batteryIcon
                        color: "#9ece6a"
                        font.family: "AtkynsonMono Nerd Font"
                        font.pixelSize: 18
                        font.bold: true
                        text: "󰁹"
                    }

                    Text {
                        id: batteryText
                        color: "#c0caf5"
                        font.pixelSize: 14
                        font.bold: true
                        // text: "--%"

                        function updateBattery(output) {
                            const lines = output.trim().split(/\n/);
                            const percent = parseInt(lines[0], 10);
                            const status = lines[1] || "";

                            if (Number.isNaN(percent)) {
                                batteryIcon.text = "󰂑";
                                // batteryText.text = "--%";
                                return;
                            }

                            // batteryText.text = percent + "%";

                            if (status === "Charging") {
                                batteryIcon.text = "󰂄";
                            } else if (percent <= 10) {
                                batteryIcon.text = "󰁺";
                            } else if (percent <= 25) {
                                batteryIcon.text = "󰁻";
                            } else if (percent <= 50) {
                                batteryIcon.text = "󰁽";
                            } else if (percent <= 75) {
                                batteryIcon.text = "󰁿";
                            } else {
                                batteryIcon.text = "󰁹";
                            }
                        }

                        Process {
                            id: batteryUpdater
                            command: ["sh", "-c", "cat /sys/class/power_supply/BAT0/capacity; cat /sys/class/power_supply/BAT0/status"]
                            running: true

                            stdout: StdioCollector {
                                onStreamFinished: batteryText.updateBattery(this.text)
                            }
                        }

                        Timer {
                            interval: 500
                            running: true
                            repeat: true
                            onTriggered: batteryUpdater.running = true
                        }
                    }
                }

                RowLayout {
                    spacing: 1

                    Text {
                        id: volumeIcon
                        color: "#7aa2f7"
                        font.family: "AtkynsonMono Nerd Font"
                        font.pixelSize: 22
                        font.bold: true
                        text: "󰕾"
                    }

                    Text {
                        id: volumeText
                        color: "#c0caf5"
                        font.pixelSize: 14
                        font.bold: true
                        // text: "--%"

                        function updateVolume(output) {
                            const muted = output.includes("[MUTED]");
                            const match = output.match(/Volume:\s+([0-9.]+)/);

                            if (!match) {
                                volumeIcon.text = "󰖁";
                                // volumeText.text = "--%";
                                return;
                            }

                            const percent = Math.round(parseFloat(match[1]) * 100);
                            // volumeText.text = percent + "%";

                            if (muted || percent === 0) {
                                volumeIcon.text = "󰝟";
                            } else if (percent < 35) {
                                volumeIcon.text = "󰕿";
                            } else if (percent < 70) {
                                volumeIcon.text = "󰖀";
                            } else {
                                volumeIcon.text = "󰕾";
                            }
                        }

                        Process {
                            id: volumeUpdater
                            command: ["wpctl", "get-volume", "@DEFAULT_AUDIO_SINK@"]
                            running: true

                            stdout: StdioCollector {
                                onStreamFinished: volumeText.updateVolume(this.text.trim())
                            }
                        }

                        Timer {
                            interval: 500
                            running: true
                            repeat: true
                            onTriggered: volumeUpdater.running = true
                        }
                    }
                }
            }
        }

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
