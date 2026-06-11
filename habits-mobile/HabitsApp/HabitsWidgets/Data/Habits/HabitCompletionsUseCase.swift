//
//  HabitCompletionsUseCase.swift
//  Habits
//
//  Created by Petru Lutenco on 10/12/25.
//

import Foundation
import Shared
import Domain

class HabitCompletionsUseCase {
    func execute() async throws -> HabitWidgetEntry {
        let habitsUseCase = await DIContainer.shared.resolve(HabitsUseCasesProtocol.self)

        async let habitsTask = habitsUseCase.getHabitsForCurrentMode()
        async let completionsTask = habitsUseCase.getCompletionsForCurrentMode()
        
        let habits = try await habitsTask
        let completions = try await completionsTask
        
        let widgetHabits = habits.map { habit in
            let completion = completions.first { $0.habitId == habit.id }
            return WidgetHabit(habit: habit, completion: completion)
        }
        
        return HabitWidgetEntry(date: Date(), habits: widgetHabits.sorted())
    }
}
