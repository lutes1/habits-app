//
//  CalendarWidgetEntry.swift
//  HabitWidgetExtension
//

import WidgetKit
import Foundation

struct CalendarWidgetEntry: TimelineEntry {
    let date: Date
    let monthName: String
    let completedDays: Set<Int>
    let firstEntryDate: Date?
    let todayCompletedCount: Int
    let todayTotalCount: Int
    let selectedHabitId: String?
    let selectedHabitTitle: String?
    let selectedActiveDays: Set<String>? // Weekday strings ("Mon", "Tue", etc.) when the selected habit is active
    let isTodayActiveForSelectedHabit: Bool

    // Per-day completion data: [day number: (completed count, total count)]
    let dayProgressData: [Int: (completed: Int, total: Int)]

    // Statistics for medium widget
    let perfectDaysCount: Int // Days where all habits were completed
    let mostCompletedHabitName: String? // Name of the most completed habit
    let mostCompletedHabitCount: Int // Number of completions for most completed habit
    let mostCompletedHabitAvailableDays: Int // Available days for most completed habit
    let selectedHabitCompletedDays: Int // Completions for selected habit
    let selectedHabitAvailableDays: Int // Available days for selected habit
}
