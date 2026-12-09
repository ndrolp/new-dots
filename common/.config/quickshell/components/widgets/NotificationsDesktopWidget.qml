import QtQuick
import "NotificationsDesktop.js" as NotificationsDesktop

// The Notifications desktop widget: the unread count and the last three
// notifications, each only its app icon and title (NotificationsDesktop.js).
// Display-only, hidden while the history is empty; Do Not Disturb, which
// only holds back toasts, doesn't touch it.
DesktopCard {
    id: notificationsCard

    // services/NotificationHistory.qml
    required property var notificationHistory

    readonly property var latest: NotificationsDesktop.latest(notificationHistory.items)
    readonly property int unreadCount: notificationHistory.unreadCount
    readonly property int rowHeight: appearance.textSize + 8

    active: desktop.notifications.enabled && NotificationsDesktop.shown(notificationHistory.items)
    widget: "notifications"
    width: 236
    // From what it lists, not from its place: the stack reads it.
    height: content.implicitHeight + 20

    Column {
        id: content

        x: 10
        y: 10
        width: parent.width - 20
        spacing: 6

        ShellText {
            width: parent.width
            text: notificationsCard.unreadCount > 0
                ? "󰂚  " + (notificationsCard.unreadCount > 99 ? "99+" : notificationsCard.unreadCount) + " UNREAD"
                : "󰂜  NOTIFICATIONS"
            color: notificationsCard.unreadCount > 0 ? notificationsCard.theme.accent
                : notificationsCard.theme.textMuted
            elide: Text.ElideRight
            font.pixelSize: notificationsCard.appearance.textSize - 3
            font.bold: true
        }

        Column {
            width: parent.width
            spacing: 2

            Repeater {
                model: notificationsCard.latest

                delegate: Row {
                    id: entryRow

                    required property var modelData

                    width: parent.width
                    height: notificationsCard.rowHeight
                    spacing: 8

                    Item {
                        width: notificationsCard.rowHeight - 4
                        height: width
                        anchors.verticalCenter: parent.verticalCenter

                        Image {
                            id: appIcon

                            anchors.fill: parent
                            source: entryRow.modelData.icon
                            sourceSize.width: width
                            sourceSize.height: height
                            fillMode: Image.PreserveAspectFit
                            asynchronous: true
                        }

                        // The bell, when it has no app icon or it won't load.
                        ShellText {
                            anchors.centerIn: parent
                            visible: appIcon.status !== Image.Ready
                            text: "󰂚"
                            color: notificationsCard.theme.textMuted
                            font.pixelSize: notificationsCard.appearance.textSize
                        }
                    }

                    ShellText {
                        width: entryRow.width - entryRow.height - entryRow.spacing
                        anchors.verticalCenter: parent.verticalCenter
                        text: entryRow.modelData.title
                        textFormat: Text.PlainText
                        color: notificationsCard.theme.text
                        elide: Text.ElideRight
                        maximumLineCount: 1
                        font.pixelSize: notificationsCard.appearance.textSize - 1
                    }
                }
            }
        }
    }
}
