//
//  StatisticsCard.swift
//  HabitWidgetExtension
//

import SwiftUI
import Core
import CommonUI

struct StatisticsCard: View {
    let entry: CalendarWidgetEntry
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        VStack(spacing: 12) {
            if entry.selectedHabitId != nil {
                // Selected habit mode
                selectedHabitStatistics
            } else {
                // No habit selected mode
                allHabitsStatistics
            }
        }
    }

    private var selectedHabitStatistics: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("\(entry.selectedHabitCompletedDays) \(entry.selectedHabitCompletedDays == 1 ? LocalizedConstants.day : LocalizedConstants.days) \(LocalizedConstants.outOf) \(entry.selectedHabitAvailableDays) \(LocalizedConstants.total)")
                .themeFont(size: 20)
                .fontWeight(.bold)
                .foregroundStyle(.primary)
                .frame(maxHeight: .infinity, alignment: .topLeading)
                .animation(.easeInOut(duration: 0.4), value: entry.selectedHabitCompletedDays)
                .id("stats-\(entry.selectedHabitCompletedDays)-\(entry.selectedHabitAvailableDays)")
                .layoutPriority(1.1)
            
            Text(encouragingMessage)
                .themeFont(size: 12)
                .fontWeight(.bold)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .animation(.easeInOut(duration: 0.4).delay(0.1), value: encouragingMessage)
                .id("message-\(encouragingMessage.hashValue)")
                .padding(.bottom)
        }
    }

    private var allHabitsStatistics: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("\(entry.perfectDaysCount) \(LocalizedConstants.perfect) \(entry.perfectDaysCount == 1 ? LocalizedConstants.day : LocalizedConstants.days) \(LocalizedConstants.thisMonth)")
                .themeFont(size: 20)
                .fontWeight(.bold)
                .foregroundStyle(.primary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .animation(.easeInOut(duration: 0.4), value: entry.perfectDaysCount)
                .id("stats-\(entry.perfectDaysCount)-\(totalDaysInMonth)")
                .layoutPriority(1.1)
            
            VStack(alignment: .leading, spacing: 8) {
                if entry.mostCompletedHabitCount < 3 {
                    Text(encouragingMessage)
                        .themeFont(size: 14)
                        .fontWeight(.medium)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .animation(.easeInOut(duration: 0.4).delay(0.1), value: encouragingMessage)
                        .id("message-\(encouragingMessage.hashValue)")
                } else if let habitName = entry.mostCompletedHabitName {
                    (
                        Text("\(habitName)").fontWeight(.black)
                        +
                        Text(" \(LocalizedConstants.leadingTheWayCombined) \(entry.mostCompletedHabitCount)/\(entry.mostCompletedHabitAvailableDays) \(entry.mostCompletedHabitCount == 1 ? LocalizedConstants.day : LocalizedConstants.days)")
                    )
                    .themeFont(size: 11)
                    .foregroundStyle(.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .animation(.easeInOut(duration: 0.4), value: habitName)
                    .id("habit-\(habitName)")
                }
            }
        }
    }
    
    private var totalDaysInMonth: Int {
        let calendar = Calendar.current
        let daysSoFar = calendar.component(.day, from: entry.date)
        return daysSoFar
    }

    private var progressPercentage: CGFloat {
        if entry.selectedHabitId != nil {
            guard entry.selectedHabitAvailableDays > 0 else { return 0 }
            return CGFloat(entry.selectedHabitCompletedDays) / CGFloat(entry.selectedHabitAvailableDays)
        } else {
            guard totalDaysInMonth > 0 else { return 0 }
            return CGFloat(entry.perfectDaysCount) / CGFloat(totalDaysInMonth)
        }
    }

    private var encouragingMessage: String {
        let dayOfMonth = Calendar.current.component(.day, from: entry.date)
        let percentage = progressPercentage

        // First few days of the month
        if dayOfMonth == 1 {
            return LocalizedConstants.encouragementNewMonth1
        } else if dayOfMonth == 2 {
            return LocalizedConstants.encouragementNewMonth2
        } else if dayOfMonth <= 5 {
            return LocalizedConstants.encouragementNewMonth3
        }

        // Based on progress
        if percentage >= 0.9 {
            return LocalizedConstants.encouragementCrushing
        } else if percentage >= 0.8 {
            return LocalizedConstants.encouragementAmazing
        } else if percentage >= 0.7 {
            return LocalizedConstants.encouragementAmazing
        } else if percentage >= 0.6 {
            return LocalizedConstants.encouragementKeepUp
        } else if percentage >= 0.5 {
            return LocalizedConstants.encouragementHalfway
        } else if percentage >= 0.3 {
            return LocalizedConstants.encouragementEveryDay
        } else if percentage > 0 {
            return LocalizedConstants.encouragementStreak
        } else {
            // No progress yet
            if dayOfMonth > 15 {
                return LocalizedConstants.encouragementNeverLate
            } else if dayOfMonth > 7 {
                return LocalizedConstants.encouragementStartToday
            } else {
                return LocalizedConstants.encouragementJourneyBegins
            }
        }
    }

    private var encouragementIcon: String {
        let dayOfMonth = Calendar.current.component(.day, from: entry.date)
        let percentage = progressPercentage

        // First few days of the month
        if dayOfMonth == 1 {
            return "calendar.badge.plus"
        } else if dayOfMonth == 2 {
            return "sunrise.fill"
        } else if dayOfMonth <= 5 {
            return "flag.fill"
        }

        // Based on progress
        if percentage >= 0.9 {
            return "trophy.fill"
        } else if percentage >= 0.8 {
            return "star.fill"
        } else if percentage >= 0.7 {
            return "flame.fill"
        } else if percentage >= 0.6 {
            return "sparkles"
        } else if percentage >= 0.5 {
            return "chart.line.uptrend.xyaxis"
        } else if percentage >= 0.3 {
            return "target"
        } else if percentage > 0 {
            return "arrow.up.circle.fill"
        } else {
            // No progress yet
            if dayOfMonth > 15 {
                return "arrow.circlepath"
            } else if dayOfMonth > 7 {
                return "bolt.fill"
            } else {
                return "rocket.fill"
            }
        }
    }

    private var encouragementIconColor: Color {
        let dayOfMonth = Calendar.current.component(.day, from: entry.date)
        let percentage = progressPercentage

        // First few days of the month
        if dayOfMonth <= 5 {
            return .purple
        }

        // Based on progress
        if percentage >= 0.8 {
            return .green
        } else if percentage >= 0.5 {
            return .orange
        } else if percentage > 0 {
            return .blue
        } else {
            return .gray
        }
    }
}
