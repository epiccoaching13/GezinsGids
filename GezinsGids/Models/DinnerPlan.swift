import Foundation
import SwiftData

/// Het Nederlandse gezins-weekmenu ("Wat eten we?"), gekoppeld aan een dag van de week.
@Model
final class DinnerPlan {
    var id: UUID = UUID()
    /// Normaliseerde datum (startOfDay in Nederlandse tijdzone).
    var dayDate: Date = Date()
    var dishTitle: String = ""
    var chefName: String = ""
    var notes: String = ""

    init(
        id: UUID = UUID(),
        dayDate: Date,
        dishTitle: String,
        chefName: String,
        notes: String = ""
    ) {
        self.id = id
        self.dayDate = Calendar.dutchMondayFirst.startOfDay(for: dayDate)
        self.dishTitle = dishTitle
        self.chefName = chefName
        self.notes = notes
    }
}
