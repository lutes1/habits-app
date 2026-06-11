//
//  CalendarWidgetProvider.swift
//  HabitWidgetExtension
//

import WidgetKit
import OSLog

struct CalendarWidgetProvider: AppIntentTimelineProvider {
    typealias Intent = SelectHabitIntent
    typealias Entry = CalendarWidgetEntry

    func placeholder(in context: Context) -> CalendarWidgetEntry {
        return CalendarWidgetEntry(
            date: Date(),
            monthName: "January",
            completedDays: [1, 5, 10, 15],
            firstEntryDate: nil,
            todayCompletedCount: 2,
            todayTotalCount: 4,
            selectedHabitId: nil,
            selectedHabitTitle: nil,
            selectedActiveDays: nil,
            isTodayActiveForSelectedHabit: false,
            dayProgressData: [1: (4, 4), 2: (2, 4), 3: (1, 4), 5: (4, 4), 10: (4, 4), 15: (4, 4)],
            perfectDaysCount: 4,
            mostCompletedHabitName: "Exercise",
            mostCompletedHabitCount: 8,
            mostCompletedHabitAvailableDays: 10,
            selectedHabitCompletedDays: 0,
            selectedHabitAvailableDays: 0
        )
    }

    func snapshot(for configuration: SelectHabitIntent, in context: Context) async -> CalendarWidgetEntry {
        let habitId = configuration.habit?.id
        let entry = try? await CalendarCompletionUseCase().execute(selectedHabitId: habitId)
        return entry ?? placeholder(in: context)
    }

    func timeline(for configuration: SelectHabitIntent, in context: Context) async -> Timeline<CalendarWidgetEntry> {
        let habitId = configuration.habit?.id
        let calendar = Calendar.current
        let now = Date()
        
        let entry = try? await CalendarCompletionUseCase().execute(selectedHabitId: habitId)
        let actualEntry = entry ?? placeholder(in: context)
        
        let nextUpdate = calendar.date(byAdding: .minute, value: 15, to: now)!
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: now)!
        let midnight = calendar.startOfDay(for: tomorrow)
        
        let finalUpdate = min(nextUpdate, midnight)
        
        return Timeline(entries: [actualEntry], policy: .after(finalUpdate))
    }
}
