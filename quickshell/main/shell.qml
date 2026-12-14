import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import QtQuick

PanelWindow {
    id: bar
    anchors { top: true; left: true; right: true }
    implicitHeight: 22
    color: "#323232"
    exclusiveZone: 22

    // Sway's sample default bar palette and font sizing.
    readonly property color foreground: "#ffffff"
    readonly property color separatorColor: "#666666"
    readonly property color focusedWorkspaceBackground: "#285577"
    readonly property color focusedWorkspaceBorder: "#4c7899"
    readonly property color activeWorkspaceBackground: "#5f676a"
    readonly property color workspaceBorder: "#333333"
    readonly property color inactiveWorkspaceText: "#5c5c5c"
    readonly property string barFont: "monospace"

    // Polybar's left side: workspaces, then the live typing-speed module.
    Row {
        id: leftModules
        anchors { left: parent.left; verticalCenter: parent.verticalCenter }
        spacing: 0

        Row {
            id: workspaceList
            spacing: 0
            Repeater {
                model: Hyprland.workspaces
                delegate: Rectangle {
                    required property var modelData
                    readonly property bool focused: modelData.focused
                    readonly property bool active: modelData.active
                    readonly property bool urgent: modelData.urgent
                    width: workspaceLabel.implicitWidth + 12
                    height: bar.height
                    color: urgent ? "#900000"
                        : focused ? bar.focusedWorkspaceBackground
                        : active ? bar.activeWorkspaceBackground : "#323232"
                    border.width: focused ? 1 : 0
                    border.color: focused ? bar.focusedWorkspaceBorder : bar.workspaceBorder
                    Text {
                        id: workspaceLabel
                        anchors.centerIn: parent
                        text: modelData.name
                        color: parent.urgent ? "#ffffff"
                            : parent.focused || parent.active ? "#ffffff" : bar.inactiveWorkspaceText
                        font { family: bar.barFont; pixelSize: 13 }
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: modelData.activate()
                    }
                }
            }
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: "|"
            color: bar.separatorColor
            font { family: bar.barFont; pixelSize: 12 }
            leftPadding: 3
            rightPadding: 3
        }
        Text {
            id: typingSpeed
            anchors.verticalCenter: parent.verticalCenter
            text: typingSpeedValue
            color: bar.foreground
            font { family: bar.barFont; pixelSize: 13 }
            leftPadding: 2
            rightPadding: 2
            property string typingSpeedValue: "# -- cpm"
            Process {
                command: ["/home/ali/.config/polybar/scripts/info-hackspeed.sh"]
                running: true
                stdout: SplitParser {
                    onRead: data => typingSpeed.typingSpeedValue = data.trim()
                }
            }
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: "|"
            color: bar.separatorColor
            font { family: bar.barFont; pixelSize: 12 }
            leftPadding: 3
            rightPadding: 3
        }
    }

    // Polybar's right side: weather, kernel, updates, and the clock.
    Row {
        id: rightModules
        anchors { right: parent.right; verticalCenter: parent.verticalCenter }
        spacing: 0

        StatusValue { id: weather; value: weatherValue.text.trim() }
        Separator { }
        StatusValue { value: "Linux " + kernelVersion.text.trim() }
        Separator { }
        StatusValue { value: updateCount.text.trim() }
        Separator { visible: batteryReading.display.length > 0 }
        StatusValue { value: batteryReading.display }
        Separator { visible: batteryReading.display.length > 0 }
        StatusValue { value: clock.text; rightPadding: 4 }
        Separator { rightPadding: 4 }
        Item {
            id: trayArea
            visible: SystemTray.items.count > 0
            width: visible ? SystemTray.items.count * 19 + 6 : 0
            height: bar.height
            Row {
                id: trayIcons
                anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                spacing: 3
                Repeater {
                    model: SystemTray.items
                    delegate: Item {
                        required property var modelData
                        width: 16
                        height: 16
                        IconImage {
                            anchors.fill: parent
                            source: modelData.icon
                            mipmap: true
                        }
                        MouseArea {
                            anchors.fill: parent
                            acceptedButtons: Qt.LeftButton | Qt.RightButton
                            cursorShape: Qt.PointingHandCursor
                            onClicked: mouse => {
                                const itemPosition = parent.mapToItem(bar, 0, 0)
                                if (mouse.button === Qt.RightButton && modelData.hasMenu)
                                    modelData.display(bar, Math.round(itemPosition.x), bar.height)
                                else if (mouse.button === Qt.LeftButton && !modelData.onlyMenu)
                                    modelData.activate()
                                else if (mouse.button === Qt.LeftButton && modelData.hasMenu)
                                    modelData.display(bar, Math.round(itemPosition.x), bar.height)
                            }
                        }
                    }
                }
            }
        }
    }

    component StatusValue: Text {
        required property string value
        color: bar.foreground
        font { family: bar.barFont; pixelSize: 13 }
        text: value
        visible: value.length > 0
        leftPadding: 2
        rightPadding: 2
        anchors.verticalCenter: parent ? parent.verticalCenter : undefined
    }

    component Separator: Text {
        color: bar.separatorColor
        font { family: bar.barFont; pixelSize: 13 }
        text: "|"
        leftPadding: 2
        rightPadding: 2
        anchors.verticalCenter: parent ? parent.verticalCenter : undefined
    }

    Text {
        id: weatherValue
        visible: false
        Process {
            id: weatherProcess
            command: ["/home/ali/.config/polybar/scripts/weather-openmap.sh"]
            running: true
            stdout: StdioCollector {
                onStreamFinished: weatherValue.text = this.text
            }
        }
        Timer {
            interval: 600000
            running: true
            repeat: true
            onTriggered: weatherProcess.running = true
        }
    }

    Text {
        id: kernelVersion
        visible: false
        Process {
            command: ["uname", "-r"]
            running: true
            stdout: StdioCollector {
                onStreamFinished: kernelVersion.text = this.text.trim()
            }
        }
    }

    Text {
        id: updateCount
        visible: false
        Process {
            id: updateProcess
            command: ["/home/ali/.config/polybar/scripts/arch_updates.sh"]
            running: true
            stdout: StdioCollector {
                onStreamFinished: updateCount.text = this.text
            }
        }
        Timer {
            interval: 60000
            running: true
            repeat: true
            onTriggered: updateProcess.running = true
        }
    }

    Text {
        id: batteryReading
        visible: false
        property string display: ""
        Process {
            id: batteryProcess
            command: ["/bin/sh", "-c", 'for d in /sys/class/power_supply/*; do [ -r "$d/type" ] || continue; [ "$(cat "$d/type" 2>/dev/null)" = Battery ] || continue; [ -r "$d/capacity" ] || continue; printf "%s|%s" "$(cat "$d/capacity")" "$(cat "$d/status" 2>/dev/null)"; exit 0; done']
            running: true
            stdout: StdioCollector {
                onStreamFinished: {
                    const fields = this.text.trim().split("|")
                    if (fields.length >= 2 && /^\d+$/.test(fields[0]))
                        batteryReading.display = fields[0] + "%" + (fields[1] === "Charging" ? " Charging" : "")
                    else
                        batteryReading.display = ""
                }
            }
        }
        Timer {
            interval: 30000
            running: true
            repeat: true
            onTriggered: batteryProcess.running = true
        }
    }

    Text {
        id: clock
        visible: false
        text: Qt.formatDateTime(new Date(), "ddd dd hh:mm AP")
        Timer {
            interval: 1000
            running: true
            repeat: true
            onTriggered: clock.text = Qt.formatDateTime(new Date(), "ddd dd hh:mm AP")
        }
    }
}
