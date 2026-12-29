import EventKit
import Foundation

/// Native iOS EventKit-koppeling om gezinsafspraken direct naar de Apple Agenda te exporteren.
@MainActor
final class EventKitService: ObservableObject {
    static let shared = EventKitService()

    private let store = EKEventStore()
    @Published var authorizationStatus: EKAuthorizationStatus
    @Published var lastStatusMessage: String?

    private init() {
        self.authorizationStatus = EKEventStore.authorizationStatus(for: .event)
    }

    func requestAccessIfNeeded() async -> Bool {
        let current = EKEventStore.authorizationStatus(for: .event)
        authorizationStatus = current
        if current == .fullAccess || current == .writeOnly {
            return true
        }

        do {
            let granted = try await store.requestFullAccessToEvents()
            authorizationStatus = EKEventStore.authorizationStatus(for: .event)
            return granted
        } catch {
            lastStatusMessage = "Geen toegang tot Apple Agenda: \(error.localizedDescription)"
            return false
        }
    }

    /// Exporteert één `CalendarEvent` naar de standaard Apple Agenda van de iPhone.
    func exportToAppleCalendar(_ event: CalendarEvent) async -> Bool {
        let granted = await requestAccessIfNeeded()
        guard granted else {
            lastStatusMessage = "Schakel agenda-toegang in via Instellingen → Privacy → Agenda's."
            return false
        }

        let ekEvent: EKEvent
        if let existingID = event.eventKitIdentifier, let found = store.event(withIdentifier: existingID) {
            ekEvent = found
        } else {
            ekEvent = EKEvent(eventStore: store)
            ekEvent.calendar = store.defaultCalendarForNewEvents
        }

        ekEvent.title = "[\(event.category.shortCode)] \(event.title)"
        ekEvent.startDate = event.startDate
        ekEvent.endDate = event.endDate
        ekEvent.isAllDay = event.isAllDay
        ekEvent.location = event.location.isEmpty ? nil : event.location
        ekEvent.notes = event.notes.isEmpty ? "Toegevoegd vanuit GezinsGids" : event.notes

        if event.reminderMinutesBefore > 0 {
            ekEvent.alarms = [EKAlarm(relativeOffset: TimeInterval(-event.reminderMinutesBefore * 60))]
        }

        switch event.recurrence {
        case .none:
            ekEvent.recurrenceRules = nil
        case .weekly:
            ekEvent.recurrenceRules = [EKRecurrenceRule(recurrenceWith: .weekly, interval: 1, end: nil)]
        case .biweekly:
            ekEvent.recurrenceRules = [EKRecurrenceRule(recurrenceWith: .weekly, interval: 2, end: nil)]
        case .monthly:
            ekEvent.recurrenceRules = [EKRecurrenceRule(recurrenceWith: .monthly, interval: 1, end: nil)]
        }

        do {
            try store.save(ekEvent, span: .thisEvent, commit: true)
            event.eventKitIdentifier = ekEvent.eventIdentifier
            lastStatusMessage = "'\(event.title)' staat nu ook in Apple Agenda!"
            return true
        } catch {
            lastStatusMessage = "Opslaan mislukt: \(error.localizedDescription)"
            return false
        }
    }
}
