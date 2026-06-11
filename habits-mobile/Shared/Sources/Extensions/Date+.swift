//
//  Date+.swift
//  
//
//  Created by Petru Lutenco on 15.04.2024.
//

import Foundation

public extension Date {
    func toUtcString() -> String {
        let formatter = ISO8601DateFormatter()
        return formatter.string(from: self)
    }
    
    func toString(formatterType: FormatterType) -> String {
        let formatter = DateFormatter()
        formatter.timeZone = .current
        formatter.dateFormat = formatterType.rawValue
        return formatter.string(from: self)
    }
    
    var isToday: Bool {
        let dayBounds = _getDayBounds(for: self)
        let now = Date()
        
        return dayBounds.0 <= now && now <= dayBounds.1
    }
    

    
    var yesterdayEndTime: Date {
        let calendar = Calendar.current
        
        // Get yesterday's date
        guard let yesterday = calendar.date(byAdding: .day, value: -1, to: self) else {
            fatalError("Could not get the yesterday date")
        }
        
        let startOfYesterday = calendar.startOfDay(for: yesterday)
        
        guard let lastMinuteYesterday = calendar.date(bySettingHour: 23, minute: 59, second: 59, of: startOfYesterday) else {
            fatalError("Could not get the yesterday date")
        }
        
        return lastMinuteYesterday
    }
    
    private func _getDayBounds(for date: Date) -> (Date, Date) {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: date)
        let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay)
        return (startOfDay, endOfDay!)
    }
    
    func convert(from fromTimeZone: TimeZone = .current, to toTimeZone: TimeZone) -> Date {
        let targetOffset = toTimeZone.secondsFromGMT(for: self)
        let currentOffset = fromTimeZone.secondsFromGMT(for: self)
        let timeInterval = TimeInterval(targetOffset - currentOffset)
        return Date(timeInterval: timeInterval, since: self)
    }
    
    enum FormatterType: String {
        case shortStringMonthAndDay = "MMM dd"
        case longMonthDayTime = "MMM d, h:mm a"
        case time = "h:mm a"
        case date = "MM.dd.YYYY"
    }
}
