//
//  HabitWidget.swift
//  HabitWidgetExtension
//

import WidgetKit
import SwiftUI
import CommonUI
import Domain

struct HabitWidget: Widget {
    let kind: String = "HabitWidget"
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: HabitWidgetProvider()) { entry in
            HabitWidgetView(entry: entry)
                .containerBackground(.pageBackground, for: .widget)
        }
        .configurationDisplayName("Habits")
        .description("View and complete your habits for today")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

@main
struct HabitWidgetBundle: WidgetBundle {
    var body: some Widget {
        HabitWidget()
        CalendarWidget()
        ChallengeWidget()
    }
}

#Preview("Small - Completion States", as: .systemSmall) {
    HabitWidget()
} timeline: {
    // Empty state - no habits
    HabitWidgetEntry(
        date: Date(),
        habits: []
    )
    
    // Single habit - not completed
    HabitWidgetEntry(
        date: Date(),
        habits: [
            WidgetHabit(
                habit: Habit(id: UUID(), title: "Morning Meditation", order: 0)
            )
        ]
    )
    
    // Single habit - completed
    HabitWidgetEntry(
        date: Date(),
        habits: [
            WidgetHabit(
                habit: Habit(id: UUID(), title: "Morning Meditation", order: 0),
                completion: HabitCompletion(id: UUID(), habitId: UUID(), date: Date(), isCompleted: true)
            )
        ]
    )
    
    // Multiple habits - 0% complete
    HabitWidgetEntry(
        date: Date(),
        habits: [
            WidgetHabit(habit: Habit(id: UUID(), title: "Exercise", order: 0)),
            WidgetHabit(habit: Habit(id: UUID(), title: "Read", order: 1)),
            WidgetHabit(habit: Habit(id: UUID(), title: "Meditate", order: 2)),
            WidgetHabit(habit: Habit(id: UUID(), title: "Journal", order: 3))
        ]
    )
    
    // Multiple habits - 50% complete
    HabitWidgetEntry(
        date: Date(),
        habits: [
            WidgetHabit(
                habit: Habit(id: UUID(), title: "Exercise", order: 0),
                completion: HabitCompletion(id: UUID(), habitId: UUID(), date: Date(), isCompleted: true)
            ),
            WidgetHabit(
                habit: Habit(id: UUID(), title: "Read", order: 1),
                completion: HabitCompletion(id: UUID(), habitId: UUID(), date: Date(), isCompleted: true)
            ),
            WidgetHabit(habit: Habit(id: UUID(), title: "Meditate", order: 2)),
            WidgetHabit(habit: Habit(id: UUID(), title: "Journal", order: 3))
        ]
    )
    
    // Multiple habits - 90% complete
    HabitWidgetEntry(
        date: Date(),
        habits: [
            WidgetHabit(
                habit: Habit(id: UUID(), title: "Exercise", order: 0),
                completion: HabitCompletion(id: UUID(), habitId: UUID(), date: Date(), isCompleted: true)
            ),
            WidgetHabit(
                habit: Habit(id: UUID(), title: "Read", order: 1),
                completion: HabitCompletion(id: UUID(), habitId: UUID(), date: Date(), isCompleted: true)
            ),
            WidgetHabit(
                habit: Habit(id: UUID(), title: "Meditate", order: 2),
                completion: HabitCompletion(id: UUID(), habitId: UUID(), date: Date(), isCompleted: true)
            ),
            WidgetHabit(
                habit: Habit(id: UUID(), title: "Journal", order: 3),
                completion: HabitCompletion(id: UUID(), habitId: UUID(), date: Date(), isCompleted: true)
            ),
            WidgetHabit(
                habit: Habit(id: UUID(), title: "Yoga", order: 4),
                completion: HabitCompletion(id: UUID(), habitId: UUID(), date: Date(), isCompleted: true)
            ),
            WidgetHabit(
                habit: Habit(id: UUID(), title: "Cook", order: 5),
                completion: HabitCompletion(id: UUID(), habitId: UUID(), date: Date(), isCompleted: true)
            ),
            WidgetHabit(
                habit: Habit(id: UUID(), title: "Study", order: 6),
                completion: HabitCompletion(id: UUID(), habitId: UUID(), date: Date(), isCompleted: true)
            ),
            WidgetHabit(
                habit: Habit(id: UUID(), title: "Code", order: 7),
                completion: HabitCompletion(id: UUID(), habitId: UUID(), date: Date(), isCompleted: true)
            ),
            WidgetHabit(
                habit: Habit(id: UUID(), title: "Paint", order: 8),
                completion: HabitCompletion(id: UUID(), habitId: UUID(), date: Date(), isCompleted: true)
            ),
            WidgetHabit(habit: Habit(id: UUID(), title: "Write", order: 9))
        ]
    )
    
    // All habits completed
    HabitWidgetEntry(
        date: Date(),
        habits: [
            WidgetHabit(
                habit: Habit(id: UUID(), title: "Exercise", order: 0),
                completion: HabitCompletion(id: UUID(), habitId: UUID(), date: Date(), isCompleted: true)
            ),
            WidgetHabit(
                habit: Habit(id: UUID(), title: "Read", order: 1),
                completion: HabitCompletion(id: UUID(), habitId: UUID(), date: Date(), isCompleted: true)
            ),
            WidgetHabit(
                habit: Habit(id: UUID(), title: "Meditate", order: 2),
                completion: HabitCompletion(id: UUID(), habitId: UUID(), date: Date(), isCompleted: true)
            )
        ]
    )
}

#Preview("Small - Large Numbers", as: .systemSmall) {
    HabitWidget()
} timeline: {
    // 10 habits - 5 completed
    HabitWidgetEntry(
        date: Date(),
        habits: [
            WidgetHabit(
                habit: Habit(id: UUID(), title: "Habit 1", order: 0),
                completion: HabitCompletion(id: UUID(), habitId: UUID(), date: Date(), isCompleted: true)
            ),
            WidgetHabit(
                habit: Habit(id: UUID(), title: "Habit 2", order: 1),
                completion: HabitCompletion(id: UUID(), habitId: UUID(), date: Date(), isCompleted: true)
            ),
            WidgetHabit(
                habit: Habit(id: UUID(), title: "Habit 3", order: 2),
                completion: HabitCompletion(id: UUID(), habitId: UUID(), date: Date(), isCompleted: true)
            ),
            WidgetHabit(
                habit: Habit(id: UUID(), title: "Habit 4", order: 3),
                completion: HabitCompletion(id: UUID(), habitId: UUID(), date: Date(), isCompleted: true)
            ),
            WidgetHabit(
                habit: Habit(id: UUID(), title: "Habit 5", order: 4),
                completion: HabitCompletion(id: UUID(), habitId: UUID(), date: Date(), isCompleted: true)
            ),
            WidgetHabit(habit: Habit(id: UUID(), title: "Habit 6", order: 5)),
            WidgetHabit(habit: Habit(id: UUID(), title: "Habit 7", order: 6)),
            WidgetHabit(habit: Habit(id: UUID(), title: "Habit 8", order: 7)),
            WidgetHabit(habit: Habit(id: UUID(), title: "Habit 9", order: 8)),
            WidgetHabit(habit: Habit(id: UUID(), title: "Habit 10", order: 9))
        ]
    )
    
    // 15 habits - 10 completed
    HabitWidgetEntry(
        date: Date(),
        habits: (0..<15).map { index in
            WidgetHabit(
                habit: Habit(id: UUID(), title: "Habit \(index + 1)", order: index),
                completion: index < 10 ? HabitCompletion(id: UUID(), habitId: UUID(), date: Date(), isCompleted: true) : nil
            )
        }
    )
}

#Preview("Medium - Within Limit", as: .systemMedium) {
    HabitWidget()
} timeline: {
    // Empty state
    HabitWidgetEntry(
        date: Date(),
        habits: []
    )
    
    // 1 habit - not completed
    HabitWidgetEntry(
        date: Date(),
        habits: [
            WidgetHabit(habit: Habit(id: UUID(), title: "Morning Exercise", order: 0))
        ]
    )
    
    // 2 habits - 1 completed
    HabitWidgetEntry(
        date: Date(),
        habits: [
            WidgetHabit(
                habit: Habit(id: UUID(), title: "Morning Exercise", order: 0),
                completion: HabitCompletion(id: UUID(), habitId: UUID(), date: Date(), isCompleted: true)
            ),
            WidgetHabit(habit: Habit(id: UUID(), title: "Read for 30 min", order: 1))
        ]
    )
    
    // 4 habits - mixed completion
    HabitWidgetEntry(
        date: Date(),
        habits: [
            WidgetHabit(
                habit: Habit(id: UUID(), title: "Exercise", order: 0),
                completion: HabitCompletion(id: UUID(), habitId: UUID(), date: Date(), isCompleted: true)
            ),
            WidgetHabit(habit: Habit(id: UUID(), title: "Read", order: 1)),
            WidgetHabit(
                habit: Habit(id: UUID(), title: "Meditate", order: 2),
                completion: HabitCompletion(id: UUID(), habitId: UUID(), date: Date(), isCompleted: true)
            ),
            WidgetHabit(habit: Habit(id: UUID(), title: "Journal", order: 3))
        ]
    )
    
    // 4 habits - all completed
    HabitWidgetEntry(
        date: Date(),
        habits: [
            WidgetHabit(
                habit: Habit(id: UUID(), title: "Exercise", order: 0),
                completion: HabitCompletion(id: UUID(), habitId: UUID(), date: Date(), isCompleted: true)
            ),
            WidgetHabit(
                habit: Habit(id: UUID(), title: "Read", order: 1),
                completion: HabitCompletion(id: UUID(), habitId: UUID(), date: Date(), isCompleted: true)
            ),
            WidgetHabit(
                habit: Habit(id: UUID(), title: "Meditate", order: 2),
                completion: HabitCompletion(id: UUID(), habitId: UUID(), date: Date(), isCompleted: true)
            ),
            WidgetHabit(
                habit: Habit(id: UUID(), title: "Journal", order: 3),
                completion: HabitCompletion(id: UUID(), habitId: UUID(), date: Date(), isCompleted: true)
            )
        ]
    )
}

#Preview("Medium - Overflow & Divider", as: .systemMedium) {
    HabitWidget()
} timeline: {
    // 6 habits - all incomplete (shows first 4)
    HabitWidgetEntry(
        date: Date(),
        habits: [
            WidgetHabit(habit: Habit(id: UUID(), title: "Exercise", order: 0)),
            WidgetHabit(habit: Habit(id: UUID(), title: "Read", order: 1)),
            WidgetHabit(habit: Habit(id: UUID(), title: "Meditate", order: 2)),
            WidgetHabit(habit: Habit(id: UUID(), title: "Journal", order: 3)),
            WidgetHabit(habit: Habit(id: UUID(), title: "Yoga", order: 4)),
            WidgetHabit(habit: Habit(id: UUID(), title: "Code", order: 5))
        ]
    )
    
    // 6 habits - all completed (shows first 4)
    HabitWidgetEntry(
        date: Date(),
        habits: [
            WidgetHabit(
                habit: Habit(id: UUID(), title: "Exercise", order: 0),
                completion: HabitCompletion(id: UUID(), habitId: UUID(), date: Date(), isCompleted: true)
            ),
            WidgetHabit(
                habit: Habit(id: UUID(), title: "Read", order: 1),
                completion: HabitCompletion(id: UUID(), habitId: UUID(), date: Date(), isCompleted: true)
            ),
            WidgetHabit(
                habit: Habit(id: UUID(), title: "Meditate", order: 2),
                completion: HabitCompletion(id: UUID(), habitId: UUID(), date: Date(), isCompleted: true)
            ),
            WidgetHabit(
                habit: Habit(id: UUID(), title: "Journal", order: 3),
                completion: HabitCompletion(id: UUID(), habitId: UUID(), date: Date(), isCompleted: true)
            ),
            WidgetHabit(
                habit: Habit(id: UUID(), title: "Yoga", order: 4),
                completion: HabitCompletion(id: UUID(), habitId: UUID(), date: Date(), isCompleted: true)
            ),
            WidgetHabit(
                habit: Habit(id: UUID(), title: "Code", order: 5),
                completion: HabitCompletion(id: UUID(), habitId: UUID(), date: Date(), isCompleted: true)
            )
        ]
    )
    
    // 7 habits - 2 incomplete, 5 completed (shows divider, 2 incomplete + 2 completed)
    HabitWidgetEntry(
        date: Date(),
        habits: [
            WidgetHabit(habit: Habit(id: UUID(), title: "Exercise", order: 0)),
            WidgetHabit(habit: Habit(id: UUID(), title: "Read", order: 1)),
            WidgetHabit(
                habit: Habit(id: UUID(), title: "Meditate", order: 2),
                completion: HabitCompletion(id: UUID(), habitId: UUID(), date: Date(), isCompleted: true)
            ),
            WidgetHabit(
                habit: Habit(id: UUID(), title: "Journal", order: 3),
                completion: HabitCompletion(id: UUID(), habitId: UUID(), date: Date(), isCompleted: true)
            ),
            WidgetHabit(
                habit: Habit(id: UUID(), title: "Yoga", order: 4),
                completion: HabitCompletion(id: UUID(), habitId: UUID(), date: Date(), isCompleted: true)
            ),
            WidgetHabit(
                habit: Habit(id: UUID(), title: "Code", order: 5),
                completion: HabitCompletion(id: UUID(), habitId: UUID(), date: Date(), isCompleted: true)
            ),
            WidgetHabit(
                habit: Habit(id: UUID(), title: "Study", order: 6),
                completion: HabitCompletion(id: UUID(), habitId: UUID(), date: Date(), isCompleted: true)
            )
        ]
    )
}

#Preview("Large - Within Limit", as: .systemLarge) {
    HabitWidget()
} timeline: {
    // Empty state
    HabitWidgetEntry(
        date: Date(),
        habits: []
    )
    
    // 2 habits - 1 completed
    HabitWidgetEntry(
        date: Date(),
        habits: [
            WidgetHabit(
                habit: Habit(id: UUID(), title: "Morning Run", description: "30 minutes cardio", order: 0),
                completion: HabitCompletion(id: UUID(), habitId: UUID(), date: Date(), isCompleted: true)
            ),
            WidgetHabit(
                habit: Habit(id: UUID(), title: "Read Book", description: "Read for at least 20 pages", order: 1)
            )
        ]
    )
    
    // 5 habits - mixed completion
    HabitWidgetEntry(
        date: Date(),
        habits: [
            WidgetHabit(
                habit: Habit(id: UUID(), title: "Exercise", description: "Morning workout", order: 0),
                completion: HabitCompletion(id: UUID(), habitId: UUID(), date: Date(), isCompleted: true)
            ),
            WidgetHabit(
                habit: Habit(id: UUID(), title: "Read", description: "Read 30 pages", order: 1)
            ),
            WidgetHabit(
                habit: Habit(id: UUID(), title: "Meditate", description: "10 min mindfulness", order: 2),
                completion: HabitCompletion(id: UUID(), habitId: UUID(), date: Date(), isCompleted: true)
            ),
            WidgetHabit(
                habit: Habit(id: UUID(), title: "Journal", description: "Write daily reflection", order: 3)
            ),
            WidgetHabit(
                habit: Habit(id: UUID(), title: "Yoga", description: "Evening stretch", order: 4),
                completion: HabitCompletion(id: UUID(), habitId: UUID(), date: Date(), isCompleted: true)
            )
        ]
    )
    
    // 8 habits - all incomplete
    HabitWidgetEntry(
        date: Date(),
        habits: [
            WidgetHabit(habit: Habit(id: UUID(), title: "Exercise", description: "Morning run", order: 0)),
            WidgetHabit(habit: Habit(id: UUID(), title: "Read", description: "30 pages", order: 1)),
            WidgetHabit(habit: Habit(id: UUID(), title: "Meditate", description: "10 minutes", order: 2)),
            WidgetHabit(habit: Habit(id: UUID(), title: "Journal", description: "Daily reflection", order: 3)),
            WidgetHabit(habit: Habit(id: UUID(), title: "Yoga", description: "Stretch routine", order: 4)),
            WidgetHabit(habit: Habit(id: UUID(), title: "Code", description: "Practice coding", order: 5)),
            WidgetHabit(habit: Habit(id: UUID(), title: "Study", description: "Learn new skill", order: 6)),
            WidgetHabit(habit: Habit(id: UUID(), title: "Cook", description: "Prepare healthy meal", order: 7))
        ]
    )
    
    // 8 habits - all completed
    HabitWidgetEntry(
        date: Date(),
        habits: [
            WidgetHabit(
                habit: Habit(id: UUID(), title: "Exercise", description: "Morning run", order: 0),
                completion: HabitCompletion(id: UUID(), habitId: UUID(), date: Date(), isCompleted: true)
            ),
            WidgetHabit(
                habit: Habit(id: UUID(), title: "Read", description: "30 pages", order: 1),
                completion: HabitCompletion(id: UUID(), habitId: UUID(), date: Date(), isCompleted: true)
            ),
            WidgetHabit(
                habit: Habit(id: UUID(), title: "Meditate", description: "10 minutes", order: 2),
                completion: HabitCompletion(id: UUID(), habitId: UUID(), date: Date(), isCompleted: true)
            ),
            WidgetHabit(
                habit: Habit(id: UUID(), title: "Journal", description: "Daily reflection", order: 3),
                completion: HabitCompletion(id: UUID(), habitId: UUID(), date: Date(), isCompleted: true)
            ),
            WidgetHabit(
                habit: Habit(id: UUID(), title: "Yoga", description: "Stretch routine", order: 4),
                completion: HabitCompletion(id: UUID(), habitId: UUID(), date: Date(), isCompleted: true)
            ),
            WidgetHabit(
                habit: Habit(id: UUID(), title: "Code", description: "Practice coding", order: 5),
                completion: HabitCompletion(id: UUID(), habitId: UUID(), date: Date(), isCompleted: true)
            ),
            WidgetHabit(
                habit: Habit(id: UUID(), title: "Study", description: "Learn new skill", order: 6),
                completion: HabitCompletion(id: UUID(), habitId: UUID(), date: Date(), isCompleted: true)
            ),
            WidgetHabit(
                habit: Habit(id: UUID(), title: "Cook", description: "Prepare healthy meal", order: 7),
                completion: HabitCompletion(id: UUID(), habitId: UUID(), date: Date(), isCompleted: true)
            )
        ]
    )
}

#Preview("Large - Overflow & Divider", as: .systemLarge) {
    HabitWidget()
} timeline: {
    // 10 habits - all incomplete (shows first 8 + 2 indicators)
    HabitWidgetEntry(
        date: Date(),
        habits: (0..<10).map { index in
            WidgetHabit(
                habit: Habit(id: UUID(), title: "Habit \(index + 1)", description: "Description \(index + 1)", order: index)
            )
        }
    )
    
    // 12 habits - all completed (shows first 8 + 4 indicators)
    HabitWidgetEntry(
        date: Date(),
        habits: (0..<12).map { index in
            WidgetHabit(
                habit: Habit(id: UUID(), title: "Habit \(index + 1)", description: "Description \(index + 1)", order: index),
                completion: HabitCompletion(id: UUID(), habitId: UUID(), date: Date(), isCompleted: true)
            )
        }
    )
    
    // 12 habits - 3 incomplete, 9 completed (shows divider, 3 incomplete + 5 completed + 4 indicators)
    HabitWidgetEntry(
        date: Date(),
        habits: (0..<12).map { index in
            WidgetHabit(
                habit: Habit(id: UUID(), title: "Habit \(index + 1)", description: "Description \(index + 1)", order: index),
                completion: index >= 3 ? HabitCompletion(id: UUID(), habitId: UUID(), date: Date(), isCompleted: true) : nil
            )
        }
    )
    
    // 15 habits - 6 incomplete, 9 completed (shows 6 incomplete + 2 completed + 7 indicators)
    HabitWidgetEntry(
        date: Date(),
        habits: (0..<15).map { index in
            WidgetHabit(
                habit: Habit(id: UUID(), title: "Habit \(index + 1)", description: "Description \(index + 1)", order: index),
                completion: index >= 6 ? HabitCompletion(id: UUID(), habitId: UUID(), date: Date(), isCompleted: true) : nil
            )
        }
    )
}

#Preview("Edge Cases - Long Text", as: .systemLarge) {
    HabitWidget()
} timeline: {
    // Very long title
    HabitWidgetEntry(
        date: Date(),
        habits: [
            WidgetHabit(
                habit: Habit(
                    id: UUID(),
                    title: "Complete a comprehensive morning routine including exercise, meditation, journaling and breakfast",
                    description: "This is a very detailed description that explains exactly what needs to be done for this habit",
                    order: 0
                )
            )
        ]
    )
    
    // Mix of long and short
    HabitWidgetEntry(
        date: Date(),
        habits: [
            WidgetHabit(
                habit: Habit(
                    id: UUID(),
                    title: "Complete morning exercise routine with stretching and cardio",
                    description: "30 minutes of exercise including warm-up and cool-down",
                    order: 0
                ),
                completion: HabitCompletion(id: UUID(), habitId: UUID(), date: Date(), isCompleted: true)
            ),
            WidgetHabit(
                habit: Habit(id: UUID(), title: "Read", order: 1)
            ),
            WidgetHabit(
                habit: Habit(
                    id: UUID(),
                    title: "Practice mindfulness meditation and breathing exercises",
                    description: "Deep breathing and body scan meditation for mental clarity",
                    order: 2
                )
            ),
            WidgetHabit(
                habit: Habit(id: UUID(), title: "X", description: "Y", order: 3),
                completion: HabitCompletion(id: UUID(), habitId: UUID(), date: Date(), isCompleted: true)
            )
        ]
    )
    
    // Habits with and without descriptions
    HabitWidgetEntry(
        date: Date(),
        habits: [
            WidgetHabit(
                habit: Habit(id: UUID(), title: "Exercise", description: "30 min cardio workout", order: 0),
                completion: HabitCompletion(id: UUID(), habitId: UUID(), date: Date(), isCompleted: true)
            ),
            WidgetHabit(habit: Habit(id: UUID(), title: "Read", order: 1)),
            WidgetHabit(
                habit: Habit(id: UUID(), title: "Meditate", description: "Morning mindfulness session", order: 2)
            ),
            WidgetHabit(habit: Habit(id: UUID(), title: "Journal", order: 3)),
            WidgetHabit(
                habit: Habit(id: UUID(), title: "Yoga", description: "Evening stretch routine", order: 4),
                completion: HabitCompletion(id: UUID(), habitId: UUID(), date: Date(), isCompleted: true)
            )
        ]
    )
}
