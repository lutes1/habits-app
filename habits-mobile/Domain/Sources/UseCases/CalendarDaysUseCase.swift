//
//  CalendarDaysUseCase.swift
//  Domain
//

import Foundation

public protocol CalendarDaysUseCaseProtocol {
    func execute(for date: Date) -> [CalendarDay]
    func isToday(_ day: CalendarDay, referenceDate: Date) -> Bool
}

public class CalendarDaysUseCase: CalendarDaysUseCaseProtocol {
    public init() {}
    
    /// Generates calendar days for a given date's month
    /// - Parameter date: The date to generate calendar days for
    /// - Returns: Array of CalendarDay objects representing the full calendar grid
    public func execute(for date: Date) -> [CalendarDay] {
        let calendar = Calendar.current

        // Get start of current month
        let startOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: date))!
        
        // Get weekday of first day (1 = Sunday, 2 = Monday, etc.)
        let firstWeekday = calendar.component(.weekday, from: startOfMonth)

        // Get locale's first day of week (1 = Sunday for US, 2 = Monday for Europe, etc.)
        let localeFirstWeekday = calendar.firstWeekday

        // Get number of days in month
        let range = calendar.range(of: .day, in: .month, for: startOfMonth)!
        let daysInMonth = range.count

        // Get previous month info for padding
        let previousMonth = calendar.date(byAdding: .month, value: -1, to: startOfMonth)!
        let daysInPreviousMonth = calendar.range(of: .day, in: .month, for: previousMonth)!.count

        // Get current day
        let currentDay = calendar.component(.day, from: date)

        var days: [CalendarDay] = []

        let paddingDays = (firstWeekday - localeFirstWeekday + 7) % 7
        
        if paddingDays > 0 {
            for day in (daysInPreviousMonth - paddingDays + 1)...daysInPreviousMonth {
                var components = calendar.dateComponents([.year, .month], from: previousMonth)
                components.day = day
                let dayDate = calendar.date(from: components)!
                days.append(CalendarDay(day: day, state: .previousMonth, date: dayDate))
            }
        }


        // Add current month days
        for day in 1...daysInMonth {
            var components = calendar.dateComponents([.year, .month], from: date)
            components.day = day
            let dayDate = calendar.date(from: components)!

            if day > currentDay {
                days.append(CalendarDay(day: day, state: .future, date: dayDate))
            } else {
                days.append(CalendarDay(day: day, state: .current, date: dayDate))
            }
        }

        // Add next month days to complete the grid (max 42 cells for 6 weeks)
        let totalCells = 42
        let remainingCells = totalCells - days.count

        if remainingCells < 7 {
            let nextMonth = calendar.date(byAdding: .month, value: 1, to: startOfMonth)!
            for day in 1...remainingCells {
                var components = calendar.dateComponents([.year, .month], from: nextMonth)
                components.day = day
                let dayDate = calendar.date(from: components)!
                days.append(CalendarDay(day: day, state: .nextMonth, date: dayDate))
            }
        }

        return days
    }

    /// Checks if a calendar day represents today
    /// - Parameters:
    ///   - day: The calendar day to check
    ///   - referenceDate: The date to compare against
    /// - Returns: True if the day is today
    public func isToday(_ day: CalendarDay, referenceDate: Date) -> Bool {
        Calendar.current.isDate(day.date, inSameDayAs: referenceDate)
    }
}

