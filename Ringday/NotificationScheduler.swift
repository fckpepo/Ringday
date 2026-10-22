import RingdayKit
import UserNotifications

@MainActor
enum NotificationScheduler {
    static func authorizeAndSync(library: CountdownLibrary) async {
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()
        switch settings.authorizationStatus {
        case .notDetermined:
            _ = try? await center.requestAuthorization(options: [.alert, .sound, .badge])
        case .denied:
            return
        default:
            break
        }
        sync(library: library)
    }

    static func sync(library: CountdownLibrary) {
        let plan = library.notificationPlan()
        let center = UNUserNotificationCenter.current()
        center.getNotificationSettings { settings in
            guard settings.authorizationStatus == .authorized || settings.authorizationStatus == .provisional else {
                return
            }
            center.getPendingNotificationRequests { requests in
                let existing = requests.map(\.identifier).filter { $0.hasPrefix("ringday.") }
                center.removePendingNotificationRequests(withIdentifiers: existing)
                for item in plan {
                    let content = UNMutableNotificationContent()
                    content.title = L10n.notificationTitle
                    content.body = L10n.notificationBody(
                        daysBefore: item.daysBefore,
                        name: item.name,
                        kind: item.kind,
                        anniversaryYears: item.anniversaryYears
                    )
                    content.sound = .default
                    let components = Calendar.current.dateComponents(
                        [.year, .month, .day, .hour, .minute],
                        from: item.fireAt
                    )
                    let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
                    let identifier = "ringday.\(item.eventID.uuidString).\(item.identifierSuffix)"
                    let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
                    center.add(request)
                }
            }
        }
    }
}
