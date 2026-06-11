//
//  CalendarGridView.swift
//  CommonUI
//

import SwiftUI
import Domain
import Foundation

public enum CellDisplayType {
    case status
    case dateAndStatus
}

public struct CalendarGridView: View {
    @Environment(\.colorScheme) private var colorScheme
    
    public let calendarDays: [CalendarDay]
    public let completedDays: Set<Date>
    public let firstEntryDate: Date?
    public let dayProgressData: [Int: (completed: Int, total: Int)]
    public let selectedActiveDays: Set<String>?
    public let cellSize: CGFloat
    public let spacing: CGFloat
    public let referenceDate: Date
    public let cellDisplayType: CellDisplayType
    public let showWeekdaysHeader: Bool
    public let onDayTap: ((CalendarDay) -> Void)?
    
    public init(
        calendarDays: [CalendarDay],
        completedDays: Set<Date>,
        firstEntryDate: Date?,
        dayProgressData: [Int: (completed: Int, total: Int)] = [:],
        selectedActiveDays: Set<String>? = nil,
        cellSize: CGFloat = 14,
        spacing: CGFloat = 4,
        referenceDate: Date = Date(),
        cellDisplayType: CellDisplayType = .status,
        showWeekdaysHeader: Bool = false,
        onDayTap: ((CalendarDay) -> Void)? = nil
    ) {
        self.calendarDays = calendarDays
        self.completedDays = completedDays
        self.firstEntryDate = firstEntryDate
        self.dayProgressData = dayProgressData
        self.selectedActiveDays = selectedActiveDays
        self.cellSize = cellSize
        self.spacing = spacing
        self.referenceDate = referenceDate
        self.cellDisplayType = cellDisplayType
        self.showWeekdaysHeader = showWeekdaysHeader
        self.onDayTap = onDayTap
    }
    
    public var body: some View {
        VStack(spacing: spacing) {
            if showWeekdaysHeader {
                weekdaysHeader
            }
            
            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), spacing: spacing), count: 7),
                spacing: spacing
            ) {
                ForEach(calendarDays, id: \.self) { (day: CalendarDay) in
                    DayCell(
                        day: day,
                        isCompleted: isCompleted(day),
                        isToday: isToday(day),
                        firstEntryDate: firstEntryDate,
                        dayProgressData: dayProgressData[day.day],
                        colorScheme: colorScheme,
                        selectedActiveDays: selectedActiveDays,
                        cellSize: cellSize,
                        cellDisplayType: cellDisplayType,
                        onTap: {
                            onDayTap?(day)
                        }
                    )
                }
            }
        }
        .frame(width: 7 * cellSize + (6 * spacing))
    }
    
    private var weekdaysHeader: some View {
        HStack(spacing: spacing) {
            ForEach(orderedWeekdays, id: \.self) { weekday in
                Text(_localizedWeekdaySymbol(for: weekday))
                    .themeFont(size: 12)
                    .fontWeight(.medium)
                    .foregroundStyle(.gray)
                    .padding(.leading, 4)
                    .frame(width: cellSize, alignment: .leading)
            }
        }
    }
    
    private var orderedWeekdays: [Weekday] {
        let allDays: [Weekday] = [.monday, .tuesday, .wednesday, .thursday, .friday, .saturday, .sunday]
        let firstWeekday = Calendar.current.firstWeekday
        
        let startDay: Weekday
        switch firstWeekday {
        case 1: startDay = .sunday
        case 2: startDay = .monday
        case 3: startDay = .tuesday
        case 4: startDay = .wednesday
        case 5: startDay = .thursday
        case 6: startDay = .friday
        case 7: startDay = .saturday
        default: startDay = .monday
        }
        
        guard let firstIndex = allDays.firstIndex(of: startDay) else {
            return allDays
        }
        
        return Array(allDays[firstIndex...]) + Array(allDays[..<firstIndex])
    }
    
    private func isCompleted(_ day: CalendarDay) -> Bool {
        let calendar = Calendar.current
        return completedDays.contains { completedDate in
            calendar.isDate(completedDate, inSameDayAs: day.date)
        }
    }
    
    private func isToday(_ day: CalendarDay) -> Bool {
        Calendar.current.isDate(day.date, inSameDayAs: referenceDate)
    }

    private func _localizedWeekdaySymbol(for weekday: Weekday) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale.current
        let symbols = formatter.shortWeekdaySymbols ?? []
        let index = weekday.weekdayNumber - 1
        if index >= 0 && index < symbols.count {
            return symbols[index]
        }
        return String(weekday.fullName.prefix(3)).capitalized(with: Locale.current)
    }
}

#Preview("Status Mode - No Header") {
    CalendarGridView(
        calendarDays: PreviewCalendarData.currentMonthDays,
        completedDays: PreviewCalendarData.completedDays,
        firstEntryDate: PreviewCalendarData.habitCreationDate,
        cellSize: 40,
        spacing: 8
    )
    .padding()
}

#Preview("Status Mode - With Header") {
    CalendarGridView(
        calendarDays: PreviewCalendarData.currentMonthDays,
        completedDays: PreviewCalendarData.completedDays,
        firstEntryDate: PreviewCalendarData.habitCreationDate,
        cellSize: 40,
        spacing: 8,
        showWeekdaysHeader: true
    )
    .padding()
}

#Preview("DateAndStatus Mode - With Header") {
    CalendarGridView(
        calendarDays: PreviewCalendarData.currentMonthDays,
        completedDays: PreviewCalendarData.completedDays,
        firstEntryDate: PreviewCalendarData.habitCreationDate,
        cellSize: 40,
        spacing: 8,
        cellDisplayType: .dateAndStatus,
        showWeekdaysHeader: true
    )
    .padding()
}

#Preview("With Active Days Filter") {
    CalendarGridView(
        calendarDays: PreviewCalendarData.currentMonthDays,
        completedDays: PreviewCalendarData.completedDays,
        firstEntryDate: PreviewCalendarData.habitCreationDate,
        selectedActiveDays: Set(["Mon", "Wed", "Fri"]),
        cellSize: 40,
        spacing: 8,
        cellDisplayType: .dateAndStatus,
        showWeekdaysHeader: true
    )
    .padding()
}

#Preview("Large Cells - History View") {
    CalendarGridView(
        calendarDays: PreviewCalendarData.last5WeeksDays,
        completedDays: PreviewCalendarData.completedDays,
        firstEntryDate: PreviewCalendarData.habitCreationDate,
        selectedActiveDays: Set(["Mon", "Tue", "Wed", "Thu", "Fri"]),
        cellSize: 48,
        spacing: 10,
        cellDisplayType: .dateAndStatus,
        showWeekdaysHeader: true
    )
    .padding()
}

#Preview("Compact Widget Style") {
    CalendarGridView(
        calendarDays: PreviewCalendarData.currentMonthDays,
        completedDays: PreviewCalendarData.completedDays,
        firstEntryDate: PreviewCalendarData.habitCreationDate,
        cellSize: 14,
        spacing: 4
    )
    .padding()
}

private enum PreviewCalendarData {
    static let calendar = Calendar.current
    static let today = Date()
    
    static var habitCreationDate: Date {
        calendar.date(byAdding: .day, value: -30, to: today)!
    }
    
    static var completedDays: Set<Date> {
        var dates: Set<Date> = []
        for offset in stride(from: -25, through: -1, by: 2) {
            if let date = calendar.date(byAdding: .day, value: offset, to: today) {
                dates.insert(date)
            }
        }
        return dates
    }
    
    static var currentMonthDays: [CalendarDay] {
        let startOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: today))!
        let firstWeekday = calendar.component(.weekday, from: startOfMonth)
        let localeFirstWeekday = calendar.firstWeekday
        let daysInMonth = calendar.range(of: .day, in: .month, for: startOfMonth)!.count
        let previousMonth = calendar.date(byAdding: .month, value: -1, to: startOfMonth)!
        let daysInPreviousMonth = calendar.range(of: .day, in: .month, for: previousMonth)!.count
        let currentDay = calendar.component(.day, from: today)
        let paddingDays = (firstWeekday - localeFirstWeekday + 7) % 7
        
        var days: [CalendarDay] = []
        
        if paddingDays > 0 {
            for day in (daysInPreviousMonth - paddingDays + 1)...daysInPreviousMonth {
                var components = calendar.dateComponents([.year, .month], from: previousMonth)
                components.day = day
                let dayDate = calendar.date(from: components)!
                days.append(CalendarDay(day: day, state: .previousMonth, date: dayDate))
            }
        }
        
        for day in 1...daysInMonth {
            var components = calendar.dateComponents([.year, .month], from: today)
            components.day = day
            let dayDate = calendar.date(from: components)!
            let state: CalendarDayCorrelation = day > currentDay ? .future : .current
            days.append(CalendarDay(day: day, state: state, date: dayDate))
        }
        
        let totalCells = 42
        let remainingCells = totalCells - days.count
        if remainingCells > 0 && remainingCells < 7 {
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
    
    static var last5WeeksDays: [CalendarDay] {
        var days: [CalendarDay] = []
        let startOfWeek = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: today))!
        let fiveWeeksAgo = calendar.date(byAdding: .weekOfYear, value: -4, to: startOfWeek)!
        let currentDay = calendar.startOfDay(for: today)
        
        for weekOffset in 0..<5 {
            let weekStart = calendar.date(byAdding: .weekOfYear, value: weekOffset, to: fiveWeeksAgo)!
            for dayOffset in 0..<7 {
                let date = calendar.date(byAdding: .day, value: dayOffset, to: weekStart)!
                let dayNumber = calendar.component(.day, from: date)
                let dayStart = calendar.startOfDay(for: date)
                let state: CalendarDayCorrelation = dayStart > currentDay ? .future : .current
                days.append(CalendarDay(day: dayNumber, state: state, date: date))
            }
        }
        
        return days
    }
}
