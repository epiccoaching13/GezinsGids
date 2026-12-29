import Foundation
import SwiftData

/// Categorie van een gezinsafspraak, gekoppeld aan SF Symbols en Nano Banana-vignetten.
enum EventCategory: String, CaseIterable, Codable, Identifiable {
    case gezin = "Gezin"
    case sport = "Handbal & Fitness"
    case schoolWerk = "School & Werk"
    case eten = "Eten & Koken"
    case feest = "Feest & Uitjes"
    case zorg = "Dokter & Zorg"
    case huishouden = "Huishouden"

    var id: String { rawValue }

    var symbolName: String {
        switch self {
        case .gezin: return "tv.fill"
        case .sport: return "figure.handball"
        case .schoolWerk: return "backpack.fill"
        case .eten: return "fork.knife"
        case .feest: return "party.popper.fill"
        case .zorg: return "cross.case.fill"
        case .huishouden: return "basket.fill"
        }
    }

    var shortCode: String {
        switch self {
        case .gezin: return "GEZ"
        case .sport: return "SPT"
        case .schoolWerk: return "SCH"
        case .eten: return "ETN"
        case .feest: return "FST"
        case .zorg: return "ZRG"
        case .huishouden: return "HSH"
        }
    }

    var accentHex: String {
        switch self {
        case .gezin: return "#F26419"
        case .sport: return "#009B8A"
        case .schoolWerk: return "#1A47B8"
        case .eten: return "#E52D27"
        case .feest: return "#D91E78"
        case .zorg: return "#E52D27"
        case .huishouden: return "#F5C400"
        }
    }

    var vignetteAssetName: String? {
        switch self {
        case .eten: return "VignetteKoken"
        case .sport: return "VignetteSport"
        case .feest: return "VignetteFeest"
        default: return nil
        }
    }
}

/// Herhalingspatroon voor terugkerende gezinsactiviteiten (zoals sporttraining of zwemles).
enum RecurrenceRule: String, CaseIterable, Codable, Identifiable {
    case none = "Eenmalig"
    case weekly = "Elke week"
    case biweekly = "Om de week"
    case monthly = "Elke maand"

    var id: String { rawValue }
}

/// Een programma-onderdeel / afspraak in het GezinsGids-spoorboekje.
@Model
final class CalendarEvent {
    var id: UUID = UUID()
    var title: String = ""
    var startDate: Date = Date()
    var endDate: Date = Date().addingTimeInterval(3600)
    var isAllDay: Bool = false
    var location: String = ""
    var notes: String = ""
    var categoryRawValue: String = EventCategory.gezin.rawValue
    var recurrenceRawValue: String = RecurrenceRule.none.rawValue
    /// Komma-gescheiden UUID-strings voor CloudKit/SwiftData-compatibiliteit.
    /// Leeg betekent: "Hele Gezin".
    var memberIDsRaw: String = ""
    var isHighlighted: Bool = false
    var isCompleted: Bool = false
    var reminderMinutesBefore: Int = 30
    var eventKitIdentifier: String?

    init(
        id: UUID = UUID(),
        title: String,
        startDate: Date,
        endDate: Date,
        isAllDay: Bool = false,
        location: String = "",
        notes: String = "",
        category: EventCategory = .gezin,
        recurrence: RecurrenceRule = .none,
        memberIDs: [UUID] = [],
        isHighlighted: Bool = false,
        isCompleted: Bool = false,
        reminderMinutesBefore: Int = 30,
        eventKitIdentifier: String? = nil
    ) {
        self.id = id
        self.title = title
        self.startDate = startDate
        self.endDate = endDate
        self.isAllDay = isAllDay
        self.location = location
        self.notes = notes
        self.categoryRawValue = category.rawValue
        self.recurrenceRawValue = recurrence.rawValue
        self.memberIDsRaw = memberIDs.map(\.uuidString).joined(separator: ",")
        self.isHighlighted = isHighlighted
        self.isCompleted = isCompleted
        self.reminderMinutesBefore = reminderMinutesBefore
        self.eventKitIdentifier = eventKitIdentifier
    }

    var category: EventCategory {
        get { EventCategory(rawValue: categoryRawValue) ?? .gezin }
        set { categoryRawValue = newValue.rawValue }
    }

    var recurrence: RecurrenceRule {
        get { RecurrenceRule(rawValue: recurrenceRawValue) ?? .none }
        set { recurrenceRawValue = newValue.rawValue }
    }

    var memberIDs: [UUID] {
        get {
            guard !memberIDsRaw.isEmpty else { return [] }
            return memberIDsRaw
                .split(separator: ",")
                .compactMap { UUID(uuidString: String($0)) }
        }
        set {
            memberIDsRaw = newValue.map(\.uuidString).joined(separator: ",")
        }
    }

    var isWholeFamily: Bool {
        memberIDs.isEmpty
    }

    var durationInterval: TimeInterval {
        max(endDate.timeIntervalSince(startDate), 900)
    }
}
