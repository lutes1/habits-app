//
//  SmallCalendarWidgetView.swift
//  HabitWidgetExtension
//

import SwiftUI
import WidgetKit
import AppIntents
import Domain
import CommonUI

struct SmallCalendarWidgetView: View {
    let entry: CalendarWidgetEntry
    @Environment(\.colorScheme) var colorScheme

    private let calendarDaysUseCase: CalendarDaysUseCaseProtocol = CalendarDaysUseCase()

    var body: some View {
        VStack(spacing: 4) {
            Group {
                if let habitTitle = entry.selectedHabitTitle {
                    Text(habitTitle)
                } else {
                    Text(entry.monthName)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .themeFont(size: 16)
            .fontWeight(.bold)
            .minimumScaleFactor(0.4)
            .layoutPriority(1.1)
            
            if entry.selectedHabitId != nil && entry.isTodayActiveForSelectedHabit {
                Button(intent: _toggleTodayIntent()) {
                    CalendarGridView(
                        calendarDays: calendarDays,
                        completedDays: _completedDates(from: entry.completedDays, calendarDays: calendarDays),
                        firstEntryDate: entry.firstEntryDate,
                        dayProgressData: entry.dayProgressData,
                        selectedActiveDays: entry.selectedActiveDays,
                        cellSize: 14,
                        spacing: 4,
                        referenceDate: entry.date
                    )
                }
                .buttonStyle(.plain)
            } else {
                CalendarGridView(
                    calendarDays: calendarDays,
                    completedDays: _completedDates(from: entry.completedDays, calendarDays: calendarDays),
                    firstEntryDate: entry.firstEntryDate,
                    dayProgressData: entry.dayProgressData,
                    selectedActiveDays: entry.selectedActiveDays,
                    cellSize: 14,
                    spacing: 4,
                    referenceDate: entry.date
                )
            }
        }
        .padding(.horizontal)
    }

    private func _toggleTodayIntent() -> ToggleHabitCompletionIntent {
        let intent = ToggleHabitCompletionIntent()
        intent.habitId = entry.selectedHabitId ?? ""

        // Pass today's date in ISO8601 format
        let formatter = ISO8601DateFormatter()
        intent.dateString = formatter.string(from: entry.date)

        return intent
    }

    private var calendarDays: [CalendarDay] {
        calendarDaysUseCase.execute(for: entry.date)
    }
    
    private func _completedDates(from completedDays: Set<Int>, calendarDays: [CalendarDay]) -> Set<Date> {
        let calendar = Calendar.current
        return Set(calendarDays.filter { completedDays.contains($0.day) && $0.state == .current }
            .map { calendar.startOfDay(for: $0.date) })
    }
}
