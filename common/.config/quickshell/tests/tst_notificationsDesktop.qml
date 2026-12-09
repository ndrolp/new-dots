import QtQuick
import QtTest
import "../components/widgets/NotificationsDesktop.js" as NotificationsDesktop

// What the Notifications desktop widget shows of the notification history:
// the last three, each only as its app icon and title, never the body, and
// nothing at all while the history is empty.
TestCase {
    name: "NotificationsDesktop"

    function record(id, fields) {
        return Object.assign({
            id: id, appName: "App " + id, appIcon: "app-" + id, image: "/tmp/photo-" + id + ".png",
            summary: "Title " + id, body: "Secret body " + id, unread: true, count: 1, resident: false
        }, fields);
    }

    function test_itShowsTheLastThreeNotificationsNewestFirst() {
        const items = [record(4), record(3), record(2), record(1)];

        compare(NotificationsDesktop.latest(items).map(entry => entry.title),
            ["Title 4", "Title 3", "Title 2"]);
    }

    function test_eachShowsOnlyItsAppIconAndTitleNeverTheBodyOrImage() {
        const entry = NotificationsDesktop.latest([record(1)])[0];

        compare(entry.title, "Title 1");
        compare(entry.icon, "image://icon/app-1?fallback=application-x-executable");
        compare(JSON.stringify(entry).indexOf("Secret"), -1);
        compare(JSON.stringify(entry).indexOf("photo"), -1);
    }

    function test_aNotificationWithoutTitleShowsItsAppName() {
        compare(NotificationsDesktop.latest([record(1, { summary: "" })])[0].title, "App 1");
    }

    function test_aNotificationWithoutAppIconHasNone() {
        compare(NotificationsDesktop.latest([record(1, { appIcon: "" })])[0].icon, "");
    }

    function test_fewerThanThreeShowAsTheyAre() {
        compare(NotificationsDesktop.latest([record(2), record(1)]).length, 2);
        compare(NotificationsDesktop.latest([]).length, 0);
    }

    function test_itShowsOnlyWhileTheHistoryHasNotifications() {
        verify(NotificationsDesktop.shown([record(1)]));
        verify(!NotificationsDesktop.shown([]));
        verify(!NotificationsDesktop.shown(undefined));
    }
}
