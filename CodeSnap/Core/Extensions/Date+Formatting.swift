import Foundation

extension Date {
    /// Returns a human-readable relative or absolute date string.
    var displayString: String {
        let calendar = Calendar.current
        let now = Date()

        if calendar.isDateInToday(self) {
            let formatter = DateFormatter()
            formatter.dateFormat = "h:mm a"
            return "Today, \(formatter.string(from: self))"
        }

        if calendar.isDateInYesterday(self) {
            let formatter = DateFormatter()
            formatter.dateFormat = "h:mm a"
            return "Yesterday, \(formatter.string(from: self))"
        }

        let daysAgo = calendar.dateComponents([.day], from: self, to: now).day ?? 0
        if daysAgo < 7 {
            let formatter = DateFormatter()
            formatter.dateFormat = "EEEE, h:mm a"
            return formatter.string(from: self)
        }

        let formatter = DateFormatter()
        if calendar.component(.year, from: self) == calendar.component(.year, from: now) {
            formatter.dateFormat = "MMM d"
        } else {
            formatter.dateFormat = "MMM d, yyyy"
        }
        return formatter.string(from: self)
    }

    /// Short date for compact displays.
    var shortDisplayString: String {
        let calendar = Calendar.current
        let now = Date()

        if calendar.isDateInToday(self) {
            let formatter = DateFormatter()
            formatter.dateFormat = "h:mm a"
            return formatter.string(from: self)
        }

        if calendar.isDateInYesterday(self) {
            return "Yesterday"
        }

        let formatter = DateFormatter()
        if calendar.component(.year, from: self) == calendar.component(.year, from: now) {
            formatter.dateFormat = "MMM d"
        } else {
            formatter.dateFormat = "MM/dd/yy"
        }
        return formatter.string(from: self)
    }
}
