//
//  CalendarWidget.swift
//  HabitWidgetExtension
//

import WidgetKit
import SwiftUI
import CommonUI
import Shared

struct CalendarWidget: Widget {
    let kind: String = "CalendarWidget"
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: kind, intent: SelectHabitIntent.self, provider: CalendarWidgetProvider()) { entry in
            CalendarWidgetContainerView(entry: entry)
                .containerBackground(.pageBackground, for: .widget)
        }
        .configurationDisplayName("Monthly Progress")
        .description("Track habit completion throughout the month. Select a specific habit or track all habits.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

struct CalendarWidgetContainerView: View {
    let entry: CalendarWidgetEntry
    @Environment(\.widgetFamily) var widgetFamily

    var body: some View {
        Group {
            switch widgetFamily {
            case .systemMedium:
                MediumCalendarWidgetView(entry: entry)
            default:
                SmallCalendarWidgetView(entry: entry)
            }
        }
        .widgetURL(WidgetDeepLink.habit(idString: entry.selectedHabitId).url)
    }
}

#Preview(as: .systemSmall) {
    CalendarWidget()
} timeline: {
    CalendarWidgetEntry(
        date: Date(),
        monthName: "November",
        completedDays: [1, 3, 5, 8, 10, 12, 15],
        firstEntryDate: Calendar.current.date(byAdding: .day, value: -20, to: Date()),
        todayCompletedCount: 3,
        todayTotalCount: 5,
        selectedHabitId: nil,
        selectedHabitTitle: nil,
        selectedActiveDays: nil,
        isTodayActiveForSelectedHabit: false,
        dayProgressData: [1: (5, 5), 2: (2, 5), 3: (5, 5), 5: (5, 5), 8: (5, 5), 10: (5, 5), 12: (5, 5), 15: (5, 5)],
        perfectDaysCount: 6,
        mostCompletedHabitName: "Work on the app while not dying",
        mostCompletedHabitCount: 8,
        mostCompletedHabitAvailableDays: 10,
        selectedHabitCompletedDays: 0,
        selectedHabitAvailableDays: 0
    )
}

#Preview("Small - Selected Habit", as: .systemSmall) {
    CalendarWidget()
} timeline: {
    CalendarWidgetEntry(
        date: Date(),
        monthName: "November",
        completedDays: [1, 3, 5, 8, 10, 12, 15],
        firstEntryDate: Calendar.current.date(byAdding: .day, value: -20, to: Date()),
        todayCompletedCount: 3,
        todayTotalCount: 5,
        selectedHabitId: "habit-123",
        selectedHabitTitle: "Work on the app while not dying",
        selectedActiveDays: ["Mon", "Tue", "Wed", "Thu", "Fri"],
        isTodayActiveForSelectedHabit: true,
        dayProgressData: [1: (1, 1), 3: (1, 1), 5: (1, 1), 8: (1, 1), 10: (1, 1), 12: (1, 1), 15: (1, 1)],
        perfectDaysCount: 6,
        mostCompletedHabitName: "Work on the app while not dying",
        mostCompletedHabitCount: 8,
        mostCompletedHabitAvailableDays: 10,
        selectedHabitCompletedDays: 7,
        selectedHabitAvailableDays: 12
    )
}

#Preview("Medium - All Habits", as: .systemMedium) {
    CalendarWidget()
} timeline: {
    CalendarWidgetEntry(
        date: Date(),
        monthName: "November",
        completedDays: [1, 3, 5, 8, 10, 12, 15],
        firstEntryDate: Calendar.current.date(byAdding: .day, value: -20, to: Date()),
        todayCompletedCount: 3,
        todayTotalCount: 5,
        selectedHabitId: nil,
        selectedHabitTitle: nil,
        selectedActiveDays: nil,
        isTodayActiveForSelectedHabit: false,
        dayProgressData: [1: (5, 5), 2: (2, 5), 3: (5, 5), 5: (5, 5), 8: (5, 5), 10: (5, 5), 12: (5, 5), 15: (5, 5)],
        perfectDaysCount: 6,
        mostCompletedHabitName: "Work on the app while not dying",
        mostCompletedHabitCount: 8,
        mostCompletedHabitAvailableDays: 10,
        selectedHabitCompletedDays: 0,
        selectedHabitAvailableDays: 0
    )
}

#Preview("Medium - Selected Habit", as: .systemMedium) {
    CalendarWidget()
} timeline: {
    CalendarWidgetEntry(
        date: Date(),
        monthName: "November",
        completedDays: [1, 3, 5, 8, 10, 12, 15],
        firstEntryDate: Calendar.current.date(byAdding: .day, value: -20, to: Date()),
        todayCompletedCount: 3,
        todayTotalCount: 5,
        selectedHabitId: "habit-123",
        selectedHabitTitle: "Work on the app while not dying",
        selectedActiveDays: ["Mon", "Tue", "Wed", "Thu", "Fri"],
        isTodayActiveForSelectedHabit: true,
        dayProgressData: [1: (1, 1), 3: (1, 1), 5: (1, 1), 8: (1, 1), 10: (1, 1), 12: (1, 1), 15: (1, 1)],
        perfectDaysCount: 6,
        mostCompletedHabitName: "Work on the app while not dying",
        mostCompletedHabitCount: 8,
        mostCompletedHabitAvailableDays: 10,
        selectedHabitCompletedDays: 7,
        selectedHabitAvailableDays: 12
    )
}
