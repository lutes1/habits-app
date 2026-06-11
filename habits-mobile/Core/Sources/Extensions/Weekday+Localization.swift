//
//  Weekday+Localization.swift
//  Core
//
//  Created by Agent on 06.12.2025.
//

import Foundation
import Domain

public extension Weekday {
    var localizedFullName: String {
        switch self {
        case .sunday: return LocalizedConstants.sunday
        case .monday: return LocalizedConstants.monday
        case .tuesday: return LocalizedConstants.tuesday
        case .wednesday: return LocalizedConstants.wednesday
        case .thursday: return LocalizedConstants.thursday
        case .friday: return LocalizedConstants.friday
        case .saturday: return LocalizedConstants.saturday
        }
    }
    
    var localizedShortName: String {
        let locale = Locale.current
        let formatter = DateFormatter()
        formatter.locale = locale
        formatter.dateFormat = "EEEEE" // Single letter weekday
        
        // Get a date for this weekday
        let calendar = Calendar.current
        var dateComponents = DateComponents()
        dateComponents.weekday = self.weekdayNumber
        
        if let date = calendar.nextDate(after: Date(), matching: dateComponents, matchingPolicy: .nextTime) {
            return formatter.string(from: date)
        }
        
        // Fallback to English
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
}
