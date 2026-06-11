//
//  HabitHistoryUseCase.swift
//  Domain
//

import Foundation

public struct HabitHistoryData {
    public let calendarDays: [CalendarDay]
    public let completedDays: Set<Date>
    public let startDate: Date
    public let endDate: Date
    
    public init(calendarDays: [CalendarDay], completedDays: Set<Date>, startDate: Date, endDate: Date) {
        self.calendarDays = calendarDays
        self.completedDays = completedDays
        self.startDate = startDate
        self.endDate = endDate
    }
}

public protocol HabitHistoryUseCaseProtocol: Sendable {
    func execute(
        habitId: UUID,
        createdAt: Date,
        referenceDate: Date
    ) async throws -> HabitHistoryData
}

public final class HabitHistoryUseCase: @unchecked Sendable, HabitHistoryUseCaseProtocol {
    private let habitsRepository: HabitsRepositoryProtocol
    private let calendarDaysUseCase: CalendarDaysUseCaseProtocol
    
    public init(
        habitsRepository: HabitsRepositoryProtocol,
        calendarDaysUseCase: CalendarDaysUseCaseProtocol
    ) {
        self.habitsRepository = habitsRepository
        self.calendarDaysUseCase = calendarDaysUseCase
    }
    
    /// Calculates habit history for the month, covering whole weeks that intersect the month
    /// - Parameters:
    ///   - habitId: The habit ID to get history for
    ///   - activeDays: Days when the habit is active
    ///   - createdAt: When the habit was created
    ///   - referenceDate: The reference date (usually today)
    /// - Returns: HabitHistoryData containing calendar days and completion information
    public func execute(
        habitId: UUID,
        createdAt: Date,
        referenceDate: Date = Date()
    ) async throws -> HabitHistoryData {
        let calendar = Calendar.current
        
        let monthInterval = calendar.dateInterval(of: .month, for: referenceDate)!
        let startOfMonth = calendar.startOfDay(for: monthInterval.start)
        let endOfMonth = calendar.startOfDay(
            for: calendar.date(byAdding: .day, value: -1, to: monthInterval.end)!
        )
        let startDate = calendar.dateInterval(of: .weekOfYear, for: startOfMonth)!.start
        let endWeekStart = calendar.dateInterval(of: .weekOfYear, for: endOfMonth)!.start
        let endDate = calendar.date(byAdding: .day, value: 6, to: endWeekStart)!
        
        var allDays: [CalendarDay] = []
        let today = calendar.startOfDay(for: referenceDate)
        var currentDate = startDate
        
        while currentDate <= endDate {
            let dayNumber = calendar.component(.day, from: currentDate)
            let state: CalendarDayCorrelation = currentDate > today ? .future : .current
            allDays.append(CalendarDay(day: dayNumber, state: state, date: currentDate))
            currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate)!
        }
        
        // Get completions for this habit in the date range
        var completedDates = Set<Date>()
        currentDate = startDate
        
        while currentDate <= endDate {
            // Check if habit was created by this date
            let habitCreatedStart = calendar.startOfDay(for: createdAt)
            let currentDateStart = calendar.startOfDay(for: currentDate)
            
            if currentDateStart >= habitCreatedStart {
                let completions = try await habitsRepository.getCompletions(for: currentDate)
                
                if let completion = completions.first(where: { $0.habitId == habitId }),
                   completion.isCompleted {
                    completedDates.insert(calendar.startOfDay(for: currentDate))
                }
            }
            
            currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate)!
        }
        
        return HabitHistoryData(
            calendarDays: allDays,
            completedDays: completedDates,
            startDate: startDate,
            endDate: endDate
        )
    }
    
}
