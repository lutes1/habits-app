//
//  HabitWidgetView.swift
//  HabitWidgetExtension
//

import SwiftUI
import WidgetKit
import AppIntents
import Domain
import CommonUI
import Core
import Shared

struct HabitWidgetView: View {
    let entry: HabitWidgetEntry
    @Environment(\.widgetFamily) var family

    var body: some View {
        Group {
            switch family {
            case .systemSmall:
                SmallHabitWidgetView(entry: entry)
            case .systemMedium:
                MediumHabitWidgetView(entry: entry)
            case .systemLarge:
                LargeHabitWidgetView(entry: entry)
            default:
                LargeHabitWidgetView(entry: entry)
            }
        }
        .foregroundStyle(.textPrimary)
        .widgetURL(WidgetDeepLink.habitsList.url)
    }
}

struct SmallHabitWidgetView: View {
    let entry: HabitWidgetEntry

    var body: some View {
        let totalHabits = entry.habits.count
        let completedCount = entry.habits.filter { $0.completion?.isCompleted == true }.count

        VStack(spacing: 8) {
            if totalHabits == 0 {
                VStack(spacing: 4) {
                    Image(systemName: "checkmark.circle")
                        .themeFont(size: 32)
                        .foregroundStyle(.gray.opacity(0.5))

                    Text(LocalizedConstants.widgetNoHabits)
                        .themeFont(size: 14)
                        .foregroundStyle(.gray)
                }
            } else {
                VStack(spacing: 4) {
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text("\(completedCount)")
                            .themeFont(size: 84).fontWeight(.bold)

                        Text("/ \(totalHabits)")
                            .themeFont(size: completedCount > 9 ? 12 : 28)
                            .foregroundStyle(.gray)
                    }

                    Text(_motivationalMessage(completed: completedCount, total: totalHabits))
                        .themeFont(size: 10)
                        .foregroundStyle(.gray)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func _motivationalMessage(completed: Int, total: Int) -> String {
        if completed == total {
            return LocalizedConstants.widgetAllDone
        } else if completed == 0 {
            return LocalizedConstants.widgetLetsJustDoIt
        } else if completed == 1 {
            return LocalizedConstants.widgetGreatStart
        } else if completed < total / 2 {
            return LocalizedConstants.widgetKeepGoing
        } else if completed < total {
            return LocalizedConstants.widgetAlmostThere
        }
        return LocalizedConstants.widgetCompleted
    }
}

// MARK: - Medium Widget View
struct MediumHabitWidgetView: View {
    let entry: HabitWidgetEntry

    var body: some View {
        let displayData = _prepareDisplayData()

        if displayData.habitsToDisplay.count == 0 {
            Text(LocalizedConstants.widgetAddHabitToGetStarted)
                .opacity(0.5)
                .font(.caption2)
        } else {
            VStack(spacing: 0) {
                Spacer()

                VStack(alignment: .leading, spacing: 8) {
                    ForEach(displayData.habitsToDisplay) { habit in
                        MediumHabitRowView(habit: habit)
                    }

                    ForEach(displayData.completedHabitsToDisplay) { habit in
                        MediumHabitRowView(habit: habit)
                    }
                }

                Spacer()

                if !displayData.message.isEmpty {
                    Text(displayData.message)
                        .opacity(0.5)
                        .font(.caption2)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                }
            }
        }
    }

    private func _prepareDisplayData() -> DisplayData {
        let maxDisplay = 4
        let totalHabits = entry.habits.count
        let completedHabits = entry.habits.filter { $0.completion?.isCompleted == true }
        let incompletedHabits = entry.habits.filter { $0.completion?.isCompleted != true }
        let completedCount = completedHabits.count
        let incompletedCount = incompletedHabits.count

        var habitsToDisplay: [WidgetHabit] = []
        var completedHabitsToDisplay: [WidgetHabit] = []
        var showDivider = false
        var message = ""

        if totalHabits <= maxDisplay {
            habitsToDisplay = entry.habits
            message = _buildMessage(completed: completedCount, total: totalHabits)
        } else {
            if completedCount == 0 {
                habitsToDisplay = Array(entry.habits.prefix(maxDisplay))
            } else if completedCount == totalHabits {
                habitsToDisplay = Array(entry.habits.prefix(maxDisplay))
            } else {
                habitsToDisplay = Array(incompletedHabits.prefix(maxDisplay))

                if incompletedCount < maxDisplay {
                    showDivider = true
                    let remainingSlots = maxDisplay - incompletedCount
                    completedHabitsToDisplay = Array(completedHabits.prefix(remainingSlots))
                }
            }

            message = _buildMessage(completed: completedCount, total: totalHabits)
        }

        return DisplayData(
            habitsToDisplay: habitsToDisplay,
            completedHabitsToDisplay: completedHabitsToDisplay,
            showDivider: showDivider,
            message: message
        )
    }

    private func _buildMessage(completed: Int, total: Int) -> String {
        if total == 0 {
            return ""
        } else if completed == 0 {
            return LocalizedConstants.habitsTodayMessage(count: total)
        } else if completed == total {
            return LocalizedConstants.widgetAllDoneCelebration
        } else {
            return LocalizedConstants.moreToGoMessage(count: total - completed)
        }
    }

    struct DisplayData {
        let habitsToDisplay: [WidgetHabit]
        let completedHabitsToDisplay: [WidgetHabit]
        let showDivider: Bool
        let message: String
    }
}

struct LargeHabitWidgetView: View {
    let entry: HabitWidgetEntry

    var body: some View {
        let displayData = _prepareDisplayData()

        if displayData.habitsToDisplay.count == 0 {
            Text(displayData.message)
                .opacity(0.5)
                .font(.caption2)
        } else {
            VStack(alignment: .leading, spacing: 12) {
                VStack(spacing: 8) {
                    ForEach(displayData.habitsToDisplay) { habit in
                        HabitRowView(habit: habit)
                    }

                    if displayData.showDivider {
                        Rectangle()
                            .fill(Color.gray.opacity(0.1))
                            .frame(height: 1)
                            .padding(.vertical, 4)
                    }

                    ForEach(displayData.completedHabitsToDisplay) { habit in
                        HabitRowView(habit: habit)
                    }
                }
                .frame(maxHeight: .infinity, alignment: .top)

                HStack {
                    Text(displayData.message)
                        .opacity(0.5)
                        .font(.caption2)

                    if !displayData.remainingHabits.isEmpty {
                        Spacer()

                        HStack(spacing: 4) {
                            ForEach(displayData.remainingHabits) { habit in
                                let isCompleted = habit.completion?.isCompleted == true
                                CompletionIndicatorView(toggled: isCompleted, size: 16)
                            }
                        }
                    }
                }
            }
        }
    }

    private func _prepareDisplayData() -> DisplayData {
        let totalHabits = entry.habits.count
        let completedHabits = entry.habits.filter { $0.completion?.isCompleted == true }
        let incompletedHabits = entry.habits.filter { $0.completion?.isCompleted != true }
        let completedCount = completedHabits.count
        let incompletedCount = incompletedHabits.count

        var habitsToDisplay: [WidgetHabit] = []
        var completedHabitsToDisplay: [WidgetHabit] = []
        var remainingHabits: [WidgetHabit] = []
        var showDivider = false
        var message = ""

        if totalHabits <= 8 {
            habitsToDisplay = entry.habits
            message = _buildMessage(completed: completedCount, total: totalHabits)
        } else {
            if completedCount == 0 {
                habitsToDisplay = Array(entry.habits.prefix(8))
                remainingHabits = Array(entry.habits.dropFirst(8))
            } else if completedCount == totalHabits {
                habitsToDisplay = Array(entry.habits.prefix(8))
                remainingHabits = Array(entry.habits.dropFirst(8))
            } else {
                habitsToDisplay = Array(incompletedHabits.prefix(8))

                if incompletedCount < 8 {
                    showDivider = true
                    let remainingSlots = 8 - incompletedCount
                    completedHabitsToDisplay = Array(completedHabits.prefix(remainingSlots))

                    let totalDisplayed = incompletedCount + remainingSlots
                    if totalHabits > totalDisplayed {
                        remainingHabits = Array(completedHabits.dropFirst(remainingSlots))
                    }
                } else {
                    remainingHabits = completedHabits + Array(incompletedHabits.dropFirst(8))
                }
            }

            message = _buildMessage(completed: completedCount, total: totalHabits)
        }

        return DisplayData(
            habitsToDisplay: habitsToDisplay,
            completedHabitsToDisplay: completedHabitsToDisplay,
            remainingHabits: remainingHabits,
            showDivider: showDivider,
            message: message
        )
    }

    private func _buildMessage(completed: Int, total: Int) -> String {
        if total == 0 {
            return LocalizedConstants.widgetKickOffPath
        } else if completed == 0 {
            return LocalizedConstants.letsGetStartedMessage(total: total)
        } else if completed == total {
            return LocalizedConstants.allHabitsCompletedMessage(total: total)
        } else {
            return LocalizedConstants.greatProgressMessage(remaining: total - completed)
        }
    }

    struct DisplayData {
        let habitsToDisplay: [WidgetHabit]
        let completedHabitsToDisplay: [WidgetHabit]
        let remainingHabits: [WidgetHabit]
        let showDivider: Bool
        let message: String
    }
}

// MARK: - Shared Components
struct HabitRowView: View {
    let habit: WidgetHabit

    var body: some View {
        _habit(habit)
    }

    private func _habit(_ habit: WidgetHabit) -> some View {
        let isCompleted = habit.completion?.isCompleted == true
        return HStack(spacing: 8) {
            Button(intent: _toggleIntent(for: habit)) {
                CompletionIndicatorView(toggled: isCompleted, size: 20)
                    .animation(.snappy(duration: 0.2), value: isCompleted)
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 4) {
                Text(habit.habit.title)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .themeFont(size: 14)

                if let description = habit.habit.description {
                    Text(description)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .foregroundStyle(.gray)
                        .themeFont(size: 12)
                }
            }
        }
        .padding(2)
    }

    private func _toggleIntent(for habit: WidgetHabit) -> ToggleHabitCompletionIntent {
        let intent = ToggleHabitCompletionIntent()
        intent.habitId = habit.habit.id.uuidString

        return intent
    }
}

struct MediumHabitRowView: View {
    let habit: WidgetHabit

    var body: some View {
        let isCompleted = habit.completion?.isCompleted == true
        HStack(spacing: 8) {
            Button(intent: _toggleIntent(for: habit)) {
                CompletionIndicatorView(toggled: isCompleted, size: 20)
                    .animation(.snappy(duration: 0.2), value: isCompleted)
            }
            .buttonStyle(.plain)

            Text(habit.habit.title)
                .frame(maxWidth: .infinity, alignment: .leading)
                .themeFont(size: 13)
                .lineLimit(1)
        }
        .padding(2)
    }

    private func _toggleIntent(for habit: WidgetHabit) -> ToggleHabitCompletionIntent {
        let intent = ToggleHabitCompletionIntent()
        intent.habitId = habit.habit.id.uuidString

        return intent
    }
}
