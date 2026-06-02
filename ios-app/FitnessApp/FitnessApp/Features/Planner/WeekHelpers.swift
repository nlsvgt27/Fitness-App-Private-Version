import Foundation

enum WeekHelpers {
    /// Montag-startender Kalender für ISO-Wochen.
    static let calendar: Calendar = {
        var cal = Calendar(identifier: .iso8601)
        cal.firstWeekday = 2
        return cal
    }()

    static func startOfWeek(containing date: Date) -> Date {
        calendar.dateInterval(of: .weekOfYear, for: date)?.start ?? date
    }

    static func endOfWeek(containing date: Date) -> Date {
        calendar.date(byAdding: .day, value: 7, to: startOfWeek(containing: date)) ?? date
    }

    static func daysOfWeek(containing date: Date) -> [Date] {
        let start = startOfWeek(containing: date)
        return (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: start) }
    }

    static func isSameDay(_ a: Date, _ b: Date) -> Bool {
        calendar.isDate(a, inSameDayAs: b)
    }

    static func germanWeekday(_ date: Date) -> String {
        let fmt = DateFormatter()
        fmt.locale = Locale(identifier: "de_DE")
        fmt.dateFormat = "EEE"
        return fmt.string(from: date)
    }

    static func germanShortDate(_ date: Date) -> String {
        let fmt = DateFormatter()
        fmt.locale = Locale(identifier: "de_DE")
        fmt.dateFormat = "d. MMM"
        return fmt.string(from: date)
    }

    static func germanWeekLabel(weekContaining date: Date) -> String {
        let start = startOfWeek(containing: date)
        let end = calendar.date(byAdding: .day, value: 6, to: start) ?? date
        let fmt = DateFormatter()
        fmt.locale = Locale(identifier: "de_DE")
        fmt.dateFormat = "d. MMM"
        return "\(fmt.string(from: start)) – \(fmt.string(from: end))"
    }
}
