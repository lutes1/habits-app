//
//  MediumCalendarWidgetView.swift
//  HabitWidgetExtension
//

import SwiftUI
import WidgetKit
import AppIntents
import CommonUI
import Domain

struct MediumCalendarWidgetView: View {
    let entry: CalendarWidgetEntry
    @Environment(\.colorScheme) var colorScheme

    private let calendarDaysUseCase: CalendarDaysUseCaseProtocol = CalendarDaysUseCase()

    var body: some View {
        VStack(spacing: 4) {
            if let habitTitle = entry.selectedHabitTitle {
                Text(habitTitle)
                    .themeFont(size: 16)
                    .fontWeight(.bold)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .animation(.easeInOut(duration: 0.3), value: habitTitle)
                    .minimumScaleFactor(0.4)
                    .layoutPriority(1.1)
            }
            
            HStack(alignment: .center, spacing: 24) {
                VStack(alignment: .leading, spacing: 8) {
                    if entry.selectedHabitTitle == nil {
                        Text(entry.monthName)
                            .themeFont(size: 16)
                            .fontWeight(.bold)
                            .minimumScaleFactor(0.4)
                    }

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
                .transition(.move(edge: .leading).combined(with: .opacity))
                .animation(.spring(response: 0.5, dampingFraction: 0.8), value: entry.date)
                
                StatisticsCard(entry: entry)
                    .frame(maxWidth: .infinity)
                    .transition(.move(edge: .trailing).combined(with: .opacity))
                    .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.1), value: entry.date)
                    .layoutPriority(1.1)
            }
        }
        .foregroundStyle(.textPrimary)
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
