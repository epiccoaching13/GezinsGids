import Foundation
import SwiftData

/// Type briefje op het Villa Achterwerk-geïnspireerde Prikbord.
enum NoteCategory: String, CaseIterable, Codable, Identifiable {
    case boodschap = "Boodschappen"
    case klusje = "Klusje"
    case memo = "Prikbord-memo"
    case belangrijk = "Niet vergeten!"

    var id: String { rawValue }

    var stampLabel: String {
        switch self {
        case .boodschap: return "SUPERMARKT"
        case .klusje: return "KLUSJE"
        case .memo: return "REDACTIE"
        case .belangrijk: return "LET OP!"
        }
    }

    var defaultColorHex: String {
        switch self {
        case .boodschap: return "#F5C400"
        case .klusje: return "#009B8A"
        case .memo: return "#FCF9F0"
        case .belangrijk: return "#E52D27"
        }
    }
}

/// Een briefje of afvinkpunt op het gezins-prikbord.
@Model
final class BulletinNote {
    var id: UUID = UUID()
    var title: String = ""
    var body: String = ""
    var categoryRawValue: String = NoteCategory.memo.rawValue
    var authorName: String = "Redactie"
    var colorHex: String = "#F5C400"
    var tiltDegrees: Double = -1.2
    var isDone: Bool = false
    var createdAt: Date = Date()

    init(
        id: UUID = UUID(),
        title: String,
        body: String = "",
        category: NoteCategory = .memo,
        authorName: String = "Gezin",
        colorHex: String? = nil,
        tiltDegrees: Double = -1.2,
        isDone: Bool = false,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.body = body
        self.categoryRawValue = category.rawValue
        self.authorName = authorName
        self.colorHex = colorHex ?? category.defaultColorHex
        self.tiltDegrees = tiltDegrees
        self.isDone = isDone
        self.createdAt = createdAt
    }

    var category: NoteCategory {
        get { NoteCategory(rawValue: categoryRawValue) ?? .memo }
        set { categoryRawValue = newValue.rawValue }
    }
}
