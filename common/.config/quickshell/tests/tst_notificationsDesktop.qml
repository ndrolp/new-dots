import QtQuick
import QtTest
import "../components/widgets" as Widgets
import "../components/widgets/NotificationsDesktop.js" as NotificationsDesktop
import "../config/DesktopWidgetsModel.js" as DesktopWidgetsModel

// What the Notifications desktop widget shows of the notification history:
// the last three, each only as its app icon and title, never the body, and
// nothing at all while the history is empty; and the widget itself, live
// over a history.
TestCase {
    name: "NotificationsDesktop"
    width: 400
    height: 400
    visible: true
    when: windowShown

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

    function test_theUnreadCountStopsAt99Plus_data() {
        return [
            { tag: "one", count: 1, text: "1" },
            { tag: "99", count: 99, text: "99" },
            { tag: "100", count: 100, text: "99+" },
            { tag: "many", count: 1234, text: "99+" }
        ];
    }

    function test_theUnreadCountStopsAt99Plus(data) {
        compare(NotificationsDesktop.countText(data.count), data.text);
    }

    function test_itShowsOnlyWhileTheHistoryHasNotifications() {
        verify(NotificationsDesktop.shown([record(1)]));
        verify(!NotificationsDesktop.shown([]));
        verify(!NotificationsDesktop.shown(undefined));
    }

    Component {
        id: widgetComponent

        Item {
            id: area

            property var items: []
            // The history's shape (services/NotificationHistory.qml), without
            // the notification server; there's no Do Not Disturb in it to look at.
            readonly property QtObject history: QtObject {
                property var items: area.items
                readonly property int unreadCount: items.reduce((count, item) => count
                    + (item.unread ? item.count : 0), 0)
            }
            property var desktop: {
                const widgets = DesktopWidgetsModel.completeDesktopWidgets({});
                widgets.notifications.enabled = true;
                return widgets;
            }
            property alias card: card

            width: 400
            height: 400

            Widgets.DesktopStack {
                id: stack

                desktop: area.desktop
            }

            Widgets.NotificationsDesktopWidget {
                id: card

                appearance: ({ textSize: 14, radius: 12 })
                desktop: area.desktop
                stack: stack
                notificationHistory: area.history
            }
        }
    }

    function make(items) {
        return createTemporaryObject(widgetComponent, this, { items: items || [] });
    }

    function texts(item) {
        let found = [];
        for (let index = 0; index < item.children.length; index++) {
            const child = item.children[index];
            if (child.visible && typeof child.text === "string" && child.font !== undefined)
                found.push(child.text);
            found = found.concat(texts(child));
        }
        return found;
    }

    function test_theWidgetShowsTheUnreadCountAndTheTitlesButNoBody() {
        const built = make([record(3, { count: 2 }), record(2), record(1, { unread: false }), record(0)]);
        const shown = texts(built.card);

        verify(built.card.visible);
        verify(shown.indexOf("󰂚  4 UNREAD") !== -1, shown);
        verify(shown.indexOf("Title 3") !== -1 && shown.indexOf("Title 1") !== -1, shown);
        compare(shown.indexOf("Title 0"), -1);
        compare(shown.filter(text => text.indexOf("Secret") !== -1), []);
    }

    function test_theWidgetFollowsTheHistoryAndHidesWhenItEmpties() {
        const built = make([]);

        verify(!built.card.visible);

        built.items = [record(1)];
        verify(built.card.visible);
        verify(texts(built.card).indexOf("Title 1") !== -1);
        const oneHigh = built.card.height;

        built.items = [record(2), record(1)];
        tryVerify(() => built.card.height > oneHigh, 1000, "it grows with what it lists");

        built.items = [record(2, { unread: false }), record(1, { unread: false })];
        verify(texts(built.card).indexOf("󰂜  NOTIFICATIONS") !== -1);

        built.items = [];
        verify(!built.card.visible);
    }

    function test_theWidgetIsOffUnlessSwitchedOn() {
        const built = make([record(1)]);

        built.desktop = DesktopWidgetsModel.completeDesktopWidgets({});
        verify(!built.card.visible);
    }
}
