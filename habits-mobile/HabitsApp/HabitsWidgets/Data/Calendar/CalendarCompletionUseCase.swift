//
//  CalendarCompletionUseCase.swift
//  HabitWidgetExtension
//

import Foundation
import Shared
import Domain
import OSLog

class CalendarCompletionUseCase {
    func execute(selectedHabitId: String? = nil) async throws -> CalendarWidgetEntry {
        await WidgetSetup.setup()
        let repo = await DIContainer.shared.resolve(HabitsRepositoryProtocol.self)

        let calendar = Calendar.current
        let now = Date()

        let monthFormatter = DateFormatter()
        monthFormatter.dateFormat = "MMMM"
        let monthName = monthFormatter.string(from: now)
        
        let allHabits = try await repo.getActiveHabits()
        
        guard !allHabits.isEmpty else {
            return CalendarWidgetEntry(
                date: now,
                monthName: monthName,
                completedDays: [],
                firstEntryDate: nil,
                todayCompletedCount: 0,
                todayTotalCount: 0,
                selectedHabitId: selectedHabitId,
                selectedHabitTitle: nil,
                selectedActiveDays: nil,
                isTodayActiveForSelectedHabit: false,
                dayProgressData: [:],
                perfectDaysCount: 0,
                mostCompletedHabitName: nil,
                mostCompletedHabitCount: 0,
                mostCompletedHabitAvailableDays: 0,
                selectedHabitCompletedDays: 0,
                selectedHabitAvailableDays: 0
            )
        }

        // Filter by selected habit if provided
        let habitsToTrack: [Habit]
        let selectedHabitTitle: String?
        let selectedActiveDays: Set<String>?
        let isTodayActiveForSelectedHabit: Bool

        if let selectedHabitId = selectedHabitId,
           let selectedHabit = allHabits.first(where: { $0.id.uuidString == selectedHabitId }) {
            habitsToTrack = [selectedHabit]
            selectedHabitTitle = selectedHabit.title
            selectedActiveDays = Set(selectedHabit.activeDays.map { $0.rawValue })

            let todayWeekday = Weekday(from: now)
            isTodayActiveForSelectedHabit = selectedHabit.activeDays.contains(todayWeekday)
        } else {
            habitsToTrack = allHabits
            selectedHabitTitle = nil
            selectedActiveDays = nil
            isTodayActiveForSelectedHabit = false
        }

        // Find the earliest habit creation date
        let firstEntryDate = habitsToTrack.map { $0.createdAt }.min()

        // Calculate today's habit completion
        let todayWeekday = Weekday(from: now)
        let todayHabits = habitsToTrack.filter { $0.activeDays.contains(todayWeekday) }
        let todayCompletions = try await repo.getCompletions(for: now)
        let todayCompletedCount = todayCompletions.filter { completion in
            completion.isCompleted && todayHabits.contains { $0.id == completion.habitId }
        }.count
        
        let todayTotalCount = todayHabits.count

        let startOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: now))!
        let range = calendar.range(of: .day, in: .month, for: startOfMonth)!
        let daysInMonth = range.count
        
        var completedDays = Set<Int>()
        var dayProgressData: [Int: (completed: Int, total: Int)] = [:]

        // Check each day in the current month up to and including today
        for day in 1...daysInMonth {
            var components = calendar.dateComponents([.year, .month], from: now)
            components.day = day
            guard let dayDate = calendar.date(from: components) else { continue }

            // Only check days up to and including today (compare by day, not time)
            let dayDateStart = calendar.startOfDay(for: dayDate)
            let todayStart = calendar.startOfDay(for: now)
            if dayDateStart > todayStart {
                break
            }

            // Filter habits active on this specific day
            let currentWeekday = Weekday(from: dayDate)
            let habitsActiveOnDay = habitsToTrack.filter { $0.activeDays.contains(currentWeekday) }

            // Skip if no habits are active on this day
            if habitsActiveOnDay.isEmpty {
                continue
            }

            // Get completions for this day
            let allCompletions = try await repo.getCompletions(for: dayDate)

            // Filter to only completions for habits we're tracking
            let activeHabitIds = Set(habitsActiveOnDay.map { $0.id })
            let relevantCompletions = allCompletions.filter { activeHabitIds.contains($0.habitId) && $0.isCompleted }
            let habitIdsWithCompletions = Set(relevantCompletions.map { $0.habitId })

            let completedCount = habitIdsWithCompletions.count
            let totalCount = activeHabitIds.count

            // Store per-day completion data
            dayProgressData[day] = (completed: completedCount, total: totalCount)

            let isCompleted = habitIdsWithCompletions == activeHabitIds

            if isCompleted {
                completedDays.insert(day)
            }
        }

        // Calculate statistics
        let perfectDaysCount = completedDays.count
        var mostCompletedHabitName: String?
        var mostCompletedHabitCount = 0
        var mostCompletedHabitAvailableDays = 0
        var selectedHabitCompletedDays = 0
        var selectedHabitAvailableDays = 0

        // Helper function to count available days for a habit in the current month
        func countAvailableDays(for habit: Habit) -> Int {
            var count = 0
            for day in 1...daysInMonth {
                var components = calendar.dateComponents([.year, .month], from: now)
                components.day = day
                guard let dayDate = calendar.date(from: components) else { continue }

                let dayDateStart = calendar.startOfDay(for: dayDate)
                let todayStart = calendar.startOfDay(for: now)
                if dayDateStart > todayStart {
                    break
                }

                let currentWeekday = Weekday(from: dayDate)
                if habit.activeDays.contains(currentWeekday) {
                    count += 1
                }
            }
            return count
        }

        if selectedHabitId != nil, let selectedHabit = habitsToTrack.first {
            // Calculate stats for selected habit
            selectedHabitAvailableDays = countAvailableDays(for: selectedHabit)

            // Count completions for selected habit
            for day in 1...daysInMonth {
                var components = calendar.dateComponents([.year, .month], from: now)
                components.day = day
                guard let dayDate = calendar.date(from: components) else { continue }

                let dayDateStart = calendar.startOfDay(for: dayDate)
                let todayStart = calendar.startOfDay(for: now)
                if dayDateStart > todayStart {
                    break
                }

                let currentWeekday = Weekday(from: dayDate)
                if selectedHabit.activeDays.contains(currentWeekday) {
                    let completions = try await repo.getCompletions(for: dayDate)
                    if completions.contains(where: { $0.habitId == selectedHabit.id && $0.isCompleted }) {
                        selectedHabitCompletedDays += 1
                    }
                }
            }
        } else {
            // Calculate stats for all habits (no habit selected)
            var habitCompletions: [UUID: Int] = [:]

            // Count completions for each habit
            for habit in allHabits {
                var completionCount = 0
                for day in 1...daysInMonth {
                    var components = calendar.dateComponents([.year, .month], from: now)
                    components.day = day
                    guard let dayDate = calendar.date(from: components) else { continue }

                    let dayDateStart = calendar.startOfDay(for: dayDate)
                    let todayStart = calendar.startOfDay(for: now)
                    if dayDateStart > todayStart {
                        break
                    }

                    let currentWeekday = Weekday(from: dayDate)
                    if habit.activeDays.contains(currentWeekday) {
                        let completions = try await repo.getCompletions(for: dayDate)
                        if completions.contains(where: { $0.habitId == habit.id && $0.isCompleted }) {
                            completionCount += 1
                        }
                    }
                }
                habitCompletions[habit.id] = completionCount
            }

            // Find most completed habit
            if let mostCompletedHabitId = habitCompletions.max(by: { $0.value < $1.value })?.key,
               let mostCompletedHabit = allHabits.first(where: { $0.id == mostCompletedHabitId }) {
                mostCompletedHabitName = mostCompletedHabit.title
                mostCompletedHabitCount = habitCompletions[mostCompletedHabitId] ?? 0
                mostCompletedHabitAvailableDays = countAvailableDays(for: mostCompletedHabit)
            }
        }

        return CalendarWidgetEntry(
            date: now,
            monthName: monthName,
            completedDays: completedDays,
            firstEntryDate: firstEntryDate,
            todayCompletedCount: todayCompletedCount,
            todayTotalCount: todayTotalCount,
            selectedHabitId: selectedHabitId,
            selectedHabitTitle: selectedHabitTitle,
            selectedActiveDays: selectedActiveDays,
            isTodayActiveForSelectedHabit: isTodayActiveForSelectedHabit,
            dayProgressData: dayProgressData,
            perfectDaysCount: perfectDaysCount,
            mostCompletedHabitName: mostCompletedHabitName,
            mostCompletedHabitCount: mostCompletedHabitCount,
            mostCompletedHabitAvailableDays: mostCompletedHabitAvailableDays,
            selectedHabitCompletedDays: selectedHabitCompletedDays,
            selectedHabitAvailableDays: selectedHabitAvailableDays
        )
    }
}
