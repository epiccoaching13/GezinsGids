import Foundation

/// Een concreet tijdslot van een `CalendarEvent` op een specifieke datum (na uitklappen van herhaling).
struct ScheduledOccurrence: Identifiable {
    let event: CalendarEvent
    let occurrenceStart: Date
    let occurrenceEnd: Date

    var id: String {
        "\(event.id.uuidString)-\(Int(occurrenceStart.timeIntervalSince1970))"
    }
}

/// Pure, goed testbare planningsmotor voor het GezinsGids-spoorboekje.
enum EventScheduleEngine {
    /// Controleert of een afspraak (inclusief wekelijkse/maandelijkse herhaling) op `day` valt.
    static func occurs(
        _ event: CalendarEvent,
        on day: Date,
        calendar: Calendar = .dutchMondayFirst
    ) -> ScheduledOccurrence? {
        let targetDay = calendar.startOfDay(for: day)
        let eventStartDay = calendar.startOfDay(for: event.startDate)

        guard targetDay >= eventStartDay else { return nil }

        let matches: Bool
        switch event.recurrence {
        case .none:
            matches = calendar.isDate(eventStartDay, inSameDayAs: targetDay)
        case .weekly:
            let diff = calendar.dateComponents([.day], from: eventStartDay, to: targetDay).day ?? -1
            matches = diff >= 0 && diff % 7 == 0
        case .biweekly:
            let diff = calendar.dateComponents([.day], from: eventStartDay, to: targetDay).day ?? -1
            matches = diff >= 0 && diff % 14 == 0
        case .monthly:
            let startDayNum = calendar.component(.day, from: eventStartDay)
            let targetDayNum = calendar.component(.day, from: targetDay)
            matches = startDayNum == targetDayNum
        }

        guard matches else { return nil }

        let timeComponents = calendar.dateComponents([.hour, .minute], from: event.startDate)
        let occurrenceStart = calendar.date(
            bySettingHour: timeComponents.hour ?? 9,
            minute: timeComponents.minute ?? 0,
            second: 0,
            of: targetDay
        ) ?? targetDay
        let occurrenceEnd = occurrenceStart.addingTimeInterval(event.durationInterval)
        return ScheduledOccurrence(
            event: event,
            occurrenceStart: occurrenceStart,
            occurrenceEnd: occurrenceEnd
        )
    }

    /// Geeft alle afspraken op een dag terug, gefilterd op optioneel geselecteerde gezinsleden.
    static func occurrences(
        for day: Date,
        from events: [CalendarEvent],
        selectedMemberIDs: Set<UUID>,
        calendar: Calendar = .dutchMondayFirst
    ) -> [ScheduledOccurrence] {
        events
            .filter { event in
                guard !selectedMemberIDs.isEmpty else { return true }
                // "Hele Gezin"-afspraken (memberIDs leeg) blijven altijd zichtbaar!
                if event.isWholeFamily { return true }
                return !selectedMemberIDs.isDisjoint(with: Set(event.memberIDs))
            }
            .compactMap { occurs($0, on: day, calendar: calendar) }
            .sorted { lhs, rhs in
                if lhs.event.isAllDay != rhs.event.isAllDay {
                    return lhs.event.isAllDay && !rhs.event.isAllDay
                }
                return lhs.occurrenceStart < rhs.occurrenceStart
            }
    }

    /// Zoekt de eerstvolgende of nu actieve uitzending/afspraak voor de Teletekst-tikker bovenin.
    static func nextBroadcast(
        from events: [CalendarEvent],
        referenceDate: Date = Date(),
        calendar: Calendar = .dutchMondayFirst
    ) -> ScheduledOccurrence? {
        let startDay = calendar.startOfDay(for: referenceDate)
        var upcoming: [ScheduledOccurrence] = []

        for offset in 0..<7 {
            guard let day = calendar.date(byAdding: .day, value: offset, to: startDay) else { continue }
            let dayItems = occurrences(for: day, from: events, selectedMemberIDs: [], calendar: calendar)
            for item in dayItems where !item.event.isCompleted {
                if item.occurrenceEnd >= referenceDate || item.event.isAllDay && offset == 0 {
                    upcoming.append(item)
                }
            }
            if !upcoming.isEmpty { break }
        }

        return upcoming.sorted { $0.occurrenceStart < $1.occurrenceStart }.first
    }
}
