//
//  SelectHabitIntent.swift
//  HabitWidgetExtension
//

import AppIntents
import WidgetKit

struct SelectHabitIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Select Habit"
    static var description = IntentDescription("Choose a specific habit to track in the calendar widget.")

    @Parameter(title: "Habit", optionsProvider: HabitOptionsProvider())
    var habit: HabitEntity?

    static var parameterSummary: some ParameterSummary {
        Summary {
            \.$habit
        }
    }

    init(habit: HabitEntity? = nil) {
        self.habit = habit
    }

    init() {
        self.habit = nil
    }
}

struct HabitOptionsProvider: DynamicOptionsProvider {
    func results() async throws -> [HabitEntity] {
        let query = HabitEntityQuery()
        return try await query.suggestedEntities()
    }

    func defaultResult() async -> HabitEntity? {
        return nil
    }
}
