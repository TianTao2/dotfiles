import Quickshell
import Quickshell.Services.Notifications

Scope {
    id: service
    required property int limit
    readonly property var notifications: server.trackedNotifications

    NotificationServer {
        id: server
        actionsSupported: true
        bodySupported: true
        bodyMarkupSupported: false
        keepOnReload: true

        onNotification: function(notification) {
            // Bound the stack; prefer removing noncritical notifications.
            const existing = server.trackedNotifications.values
            if (existing.length >= service.limit && !existing.includes(notification)) {
                const oldest = existing.find(n => n.urgency !== NotificationUrgency.Critical)
                if (oldest) oldest.expire()
                else if (notification.urgency !== NotificationUrgency.Critical) return
                else existing[0].expire()
            }
            notification.tracked = true
        }
    }
}
