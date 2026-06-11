//
//  Weekday.swift
//  Domain
//

import Foundation

public enum Weekday: String, Codable, CaseIterable, Sendable, Hashable {
    case sunday = "Sun"
    case monday = "Mon"
    case tuesday = "Tue"
    case wednesday = "Wed"
    case thursday = "Thu"
    case friday = "Fri"
    case saturday = "Sat"

    public var shortName: String {
        switch self {
        case .sunday: return "S"
        case .monday: return "M"
        case .tuesday: return "T"
        case .wednesday: return "W"
        case .thursday: return "T"
        case .friday: return "F"
        case .saturday: return "S"
        }
    }

    public var displayName: String {
        return self.rawValue
    }

    public var fullName: String {
        switch self {
        case .sunday: return "Sunday"
        case .monday: return "Monday"
        case .tuesday: return "Tuesday"
        case .wednesday: return "Wednesday"
        case .thursday: return "Thursday"
        case .friday: return "Friday"
        case .saturday: return "Saturday"
        }
    }

    /// Weekday number compatible with Calendar.weekday (1 = Sunday, 2 = Monday, ...)
    public var weekdayNumber: Int {
        switch self {
        case .sunday: return 1
        case .monday: return 2
        case .tuesday: return 3
        case .wednesday: return 4
        case .thursday: return 5
        case .friday: return 6
        case .saturday: return 7
        }
    }

    public init(from date: Date) {
        let calendar = Calendar.current
        let weekdayComponent = calendar.component(.weekday, from: date)
        
        // Calendar.weekday: 1 = Sunday, 2 = Monday, ..., 7 = Saturday
        switch weekdayComponent {
        case 1: self = .sunday
        case 2: self = .monday
        case 3: self = .tuesday
        case 4: self = .wednesday
        case 5: self = .thursday
        case 6: self = .friday
        case 7: self = .saturday
        default: self = .sunday
        }
    }

    /// Finds the next weekday from the given array, starting from the current weekday
    public static func nextWeekday(from currentDay: Weekday, in activeDays: [Weekday]) -> Weekday? {
        guard !activeDays.isEmpty else { return nil }

        // Sort by weekday number for correct day order
        let sortedDays = activeDays.sorted { $0.weekdayNumber < $1.weekdayNumber }

        // Find the next day after current day
        if let nextDay = sortedDays.first(where: { $0.weekdayNumber > currentDay.weekdayNumber }) {
            return nextDay
        }

        // If no day after current, wrap around to first day of week
        return sortedDays.first
    }
}
