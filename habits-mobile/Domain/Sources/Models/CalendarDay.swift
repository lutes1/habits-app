//
//  CalendarDay.swift
//  Domain
//

import Foundation

public struct CalendarDay: Hashable {
    public let day: Int
    public let state: CalendarDayCorrelation
    public let date: Date

    public init(day: Int, state: CalendarDayCorrelation, date: Date) {
        self.day = day
        self.state = state
        self.date = date
    }
}

public enum CalendarDayCorrelation {
    case previousMonth
    case current
    case future
    case nextMonth
}
