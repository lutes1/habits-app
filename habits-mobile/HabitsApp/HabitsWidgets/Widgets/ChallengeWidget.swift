//
//  ChallengeWidget.swift
//  HabitWidgetExtension
//

import WidgetKit
import SwiftUI
import CommonUI

struct ChallengeWidget: Widget {
    let kind: String = "ChallengeWidget"
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: kind, intent: SelectChallengeIntent.self, provider: ChallengeWidgetProvider()) { entry in
            ChallengeWidgetView(entry: entry)
                .containerBackground(.pageBackground, for: .widget)
        }
        .configurationDisplayName("Challenge Tracker")
        .description("Track your challenge progress.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

#Preview("Challenge Progress States", as: .systemSmall) {
    ChallengeWidget()
} timeline: {
    // Just started - not completed today
    ChallengeWidgetEntry(
        date: Date(),
        challengeId: "1",
        challengeTitle: "30 Days of Code and still some more code because it's never too much code",
        isCompletedToday: false,
        remainingDays: 30,
        skippedDays: 0
    )
    
    // Just started - completed today
    ChallengeWidgetEntry(
        date: Date(),
        challengeId: "2",
        challengeTitle: "30 Days of Code",
        isCompletedToday: true,
        remainingDays: 29,
        skippedDays: 0
    )
    
    // Mid-progress - not completed today
    ChallengeWidgetEntry(
        date: Date(),
        challengeId: "3",
        challengeTitle: "Morning Meditation",
        isCompletedToday: false,
        remainingDays: 15,
        skippedDays: 0
    )
    
    // Mid-progress - completed today
    ChallengeWidgetEntry(
        date: Date(),
        challengeId: "4",
        challengeTitle: "Morning Meditation",
        isCompletedToday: true,
        remainingDays: 14,
        skippedDays: 0
    )
    
    // Almost complete - not completed today
    ChallengeWidgetEntry(
        date: Date(),
        challengeId: "5",
        challengeTitle: "Read Daily",
        isCompletedToday: false,
        remainingDays: 3,
        skippedDays: 0
    )
    
    // Almost complete - completed today
    ChallengeWidgetEntry(
        date: Date(),
        challengeId: "6",
        challengeTitle: "Read Daily",
        isCompletedToday: true,
        remainingDays: 2,
        skippedDays: 0
    )
    
    // One day left - not completed
    ChallengeWidgetEntry(
        date: Date(),
        challengeId: "7",
        challengeTitle: "Final Day Challenge",
        isCompletedToday: false,
        remainingDays: 1,
        skippedDays: 0
    )
    
    // Completed challenge (0 remaining)
    ChallengeWidgetEntry(
        date: Date(),
        challengeId: "8",
        challengeTitle: "Challenge Complete!",
        isCompletedToday: true,
        remainingDays: 0,
        skippedDays: 0
    )
}

#Preview("Long Titles", as: .systemSmall) {
    ChallengeWidget()
} timeline: {
    // Very long title
    ChallengeWidgetEntry(
        date: Date(),
        challengeId: "9",
        challengeTitle: "Complete 100 Pushups Every Single Day Without Fail",
        isCompletedToday: false,
        remainingDays: 42,
        skippedDays: 0
    )
    
    // Medium long title
    ChallengeWidgetEntry(
        date: Date(),
        challengeId: "10",
        challengeTitle: "Daily Water Intake Challenge",
        isCompletedToday: true,
        remainingDays: 18,
        skippedDays: 0
    )
    
    // Short title
    ChallengeWidgetEntry(
        date: Date(),
        challengeId: "11",
        challengeTitle: "Run",
        isCompletedToday: false,
        remainingDays: 7,
        skippedDays: 0
    )
}

#Preview("Edge Cases", as: .systemSmall) {
    ChallengeWidget()
} timeline: {
    // No challenge selected
    ChallengeWidgetEntry(
        date: Date(),
        challengeId: nil,
        challengeTitle: nil,
        isCompletedToday: false,
        remainingDays: 0,
        skippedDays: 0
    )
    
    // Large number of remaining days
    ChallengeWidgetEntry(
        date: Date(),
        challengeId: "12",
        challengeTitle: "100 Day Transform",
        isCompletedToday: false,
        remainingDays: 100,
        skippedDays: 0
    )
    
    // Zero days remaining - not completed
    ChallengeWidgetEntry(
        date: Date(),
        challengeId: "13",
        challengeTitle: "Last Chance",
        isCompletedToday: false,
        remainingDays: 0,
        skippedDays: 0
    )
    
    // Zero days remaining - completed
    ChallengeWidgetEntry(
        date: Date(),
        challengeId: "14",
        challengeTitle: "Success!",
        isCompletedToday: true,
        remainingDays: 0,
        skippedDays: 0
    )
}

#Preview("Completion States", as: .systemSmall) {
    ChallengeWidget()
} timeline: {
    // Not completed - tap to complete
    ChallengeWidgetEntry(
        date: Date(),
        challengeId: "15",
        challengeTitle: "Daily Workout",
        isCompletedToday: false,
        remainingDays: 20,
        skippedDays: 0
    )
    
    // Completed - tap to uncomplete
    ChallengeWidgetEntry(
        date: Date(),
        challengeId: "16",
        challengeTitle: "Daily Workout",
        isCompletedToday: true,
        remainingDays: 19,
        skippedDays: 0
    )
    
    // Not completed - different challenge
    ChallengeWidgetEntry(
        date: Date(),
        challengeId: "17",
        challengeTitle: "Gratitude Journal",
        isCompletedToday: false,
        remainingDays: 25,
        skippedDays: 0
    )
    
    // Completed - different challenge
    ChallengeWidgetEntry(
        date: Date(),
        challengeId: "18",
        challengeTitle: "Gratitude Journal",
        isCompletedToday: true,
        remainingDays: 24,
        skippedDays: 0
    )
}

#Preview("Medium Layout", as: .systemMedium) {
    ChallengeWidget()
} timeline: {
    ChallengeWidgetEntry(
        date: Date(),
        challengeId: "19",
        challengeTitle: "Consistency Sprint",
        isCompletedToday: false,
        remainingDays: 18,
        skippedDays: 0,
        completedDays: Set([1, 3, 5, 7, 9, 11]),
        firstEntryDate: Calendar.current.date(byAdding: .day, value: -12, to: Date())
    )
}
