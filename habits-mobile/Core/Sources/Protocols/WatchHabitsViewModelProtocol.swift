//
//  WatchHabitsViewModelProtocol.swift
//  Core
//

import Foundation
import Domain

@MainActor
public protocol WatchHabitsViewModelProtocol: AnyObject, Observable {
    var habits: [Habit] { get }
    var completions: Set<HabitCompletion> { get }
    var isLoading: Bool { get }
    var isLoggedIn: Bool { get }
    var isSyncing: Bool { get }
    
    func loadHabits()
    func isHabitCompleted(_ habitId: UUID) -> Bool
    func toggleHabitCompletion(for habit: Habit)
}
