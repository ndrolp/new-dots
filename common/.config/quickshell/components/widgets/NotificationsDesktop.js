.pragma library

.import "../IconSource.js" as IconSource

// What the Notifications desktop widget shows of the notification history
// (services/NotificationHistory.qml): pure logic, no Quickshell. The desktop
// is often in view of anyone nearby, so a notification shows only its app
// icon and title: never its body, nor its image.

const shownCount = 3;

// The unread count as the widget writes it: "99+" past 99.
function countText(count) {
    return count > 99 ? "99+" : String(count);
}

// Whether the widget shows: only while the history has notifications.
function shown(items) {
    return !!items && items.length > 0;
}

// The last notifications, newest first, as { id, icon, title }: `icon` is the
// app icon's image source, "" when it has none; `title` its summary, or its
// app's name when it has none.
function latest(items) {
    return (items || []).slice(0, shownCount).map(item => ({
        id: item.id,
        icon: item.appIcon ? IconSource.forName(item.appIcon) : "",
        title: item.summary || item.appName || ""
    }));
}
