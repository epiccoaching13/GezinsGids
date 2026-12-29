import Foundation

extension Calendar {
    /// Nederlandse ISO-kalender waarbij de week op maandag begint.
    static var dutchMondayFirst: Calendar {
        var cal = Calendar(identifier: .iso8601)
        cal.locale = Locale(identifier: "nl_NL")
        cal.firstWeekday = 2 // Maandag
        cal.minimumDaysInFirstWeek = 4
        return cal
    }
}

enum DutchDateFormatter {
    static let locale = Locale(identifier: "nl_NL")

    static let timeOnly: DateFormatter = {
        let df = DateFormatter()
        df.locale = locale
        df.dateFormat = "HH:mm"
        return df
    }()

    static let shortWeekday: DateFormatter = {
        let df = DateFormatter()
        df.locale = locale
        df.dateFormat = "EE"
        return df
    }()

    static let fullDayHeader: DateFormatter = {
        let df = DateFormatter()
        df.locale = locale
        df.dateFormat = "EEEE d MMMM"
        return df
    }()

    static let monthYear: DateFormatter = {
        let df = DateFormatter()
        df.locale = locale
        df.dateFormat = "MMMM yyyy"
        return df
    }()

    static let compactDate: DateFormatter = {
        let df = DateFormatter()
        df.locale = locale
        df.dateFormat = "d MMM"
        return df
    }()

    static func weekNumber(for date: Date) -> Int {
        Calendar.dutchMondayFirst.component(.weekOfYear, from: date)
    }

    static func weekDays(containing date: Date) -> [Date] {
        let cal = Calendar.dutchMondayFirst
        let startOfDay = cal.startOfDay(for: date)
        let weekday = cal.component(.weekday, from: startOfDay)
        // ISO: maandag = 2 ... zondag = 1
        let daysFromMonday = (weekday + 5) % 7
        guard let monday = cal.date(byAdding: .day, value: -daysFromMonday, to: startOfDay) else {
            return [startOfDay]
        }
        return (0..<7).compactMap { cal.date(byAdding: .day, value: $0, to: monday) }
    }

    /// Bouwt een volledig maandraster op (altijd veelvoud van 7, beginnend op maandag).
    static func monthGridDates(for monthDate: Date) -> [Date] {
        let cal = Calendar.dutchMondayFirst
        guard let monthInterval = cal.dateInterval(of: .month, for: monthDate) else { return [] }
        let firstOfMonth = monthInterval.start
        let weekday = cal.component(.weekday, from: firstOfMonth)
        let leadingDays = (weekday + 5) % 7

        guard let gridStart = cal.date(byAdding: .day, value: -leadingDays, to: firstOfMonth),
              let dayRange = cal.range(of: .day, in: .month, for: firstOfMonth) else {
            return []
        }

        let totalDays = leadingDays + dayRange.count
        let totalCells = ((totalDays + 6) / 7) * 7
        return (0..<totalCells).compactMap { cal.date(byAdding: .day, value: $0, to: gridStart) }
    }

    static let weekdayHeaders: [String] = ["MA", "DI", "WO", "DO", "VR", "ZA", "ZO"]
}
