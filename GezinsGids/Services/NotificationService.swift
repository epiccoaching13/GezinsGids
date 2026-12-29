import Foundation
import UserNotifications

/// Native iOS-notificaties met knipoog naar de VPRO-omroepstijl.
@MainActor
final class NotificationService: ObservableObject {
    static let shared = NotificationService()

    @Published var isAuthorized = false

    private init() {
        Task { await refreshAuthorizationStatus() }
    }

    func refreshAuthorizationStatus() async {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        isAuthorized = settings.authorizationStatus == .authorized
    }

    func requestPermission() async -> Bool {
        do {
            let granted = try await UNUserNotificationCenter.current()
                .requestAuthorization(options: [.alert, .badge, .sound])
            isAuthorized = granted
            return granted
        } catch {
            return false
        }
    }

    func scheduleReminder(for event: CalendarEvent) async {
        guard event.reminderMinutesBefore > 0 else { return }
        if !isAuthorized {
            let ok = await requestPermission()
            guard ok else { return }
        }

        let triggerDate = event.startDate.addingTimeInterval(TimeInterval(-event.reminderMinutesBefore * 60))
        guard triggerDate > Date() else { return }

        let content = UNMutableNotificationContent()
        content.title = "STRAKS OP HET PROGRAMMA"
        let timeLabel = DutchDateFormatter.timeOnly.string(from: event.startDate)
        content.body = "\(timeLabel) — \(event.title)" + (event.location.isEmpty ? "" : " (\(event.location))")
        content.sound = .default

        let comps = Calendar.dutchMondayFirst.dateComponents(
            [.year, .month, .day, .hour, .minute],
            from: triggerDate
        )
        let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
        let request = UNNotificationRequest(
            identifier: "gezinsgids-\(event.id.uuidString)",
            content: content,
            trigger: trigger
        )

        try? await UNUserNotificationCenter.current().add(request)
    }

    func cancelReminder(for eventID: UUID) {
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(withIdentifiers: ["gezinsgids-\(eventID.uuidString)"])
    }
}
