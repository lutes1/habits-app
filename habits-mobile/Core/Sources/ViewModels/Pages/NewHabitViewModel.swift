//
//  NewHabitViewModel.swift
//  Core
//
//  Created by AI on 22.04.2025.
//

import Foundation
import Domain

@MainActor
public protocol NewHabitPageActionsProtocol {
    func onSaveNewHabit(_ habit: Habit)
    func dismiss()
}

@MainActor
public protocol NewHabitViewModelProtocol: ViewModelProtocol {
    var title: String { get set }
    var description: String { get set }
    var isValid: Bool { get }
    var hasNotes: Bool { get set }
    var activeDays: [Weekday] { get set }

    func initialize(actions: NewHabitPageActionsProtocol)
    func cancel()
    func save()
}

@MainActor
@Observable
class NewHabitViewModel: ViewModel, NewHabitViewModelProtocol {
    private var _actions: NewHabitPageActionsProtocol!

    var title: String = ""
    var description: String = ""
    var hasNotes = false
    var activeDays: [Weekday] = Weekday.allCases

    var isValid: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !activeDays.isEmpty
    }

    func initialize(actions: NewHabitPageActionsProtocol) {
        _actions = actions
    }

    func save() {
        let habit = Habit(
            id: UUID(),
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            description: description.isEmpty ? nil : description,
            activeDays: activeDays
        )

        _actions.onSaveNewHabit(habit)
    }

    func cancel() {
        _actions.dismiss()
    }
}
