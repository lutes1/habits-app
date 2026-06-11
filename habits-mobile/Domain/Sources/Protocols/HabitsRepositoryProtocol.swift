//
//  HabitsRepositoryProtocol.swift
//  Domain
//
//  Created by Petru Lutenco on 4/23/25.
//

import Foundation

public protocol HabitsRepositoryProtocol: Actor {
    func updateOrInsert(habit: Habit) async throws
    func add(completion: HabitCompletion) async throws
    func toggleCompletion(habitId: UUID, date: Date) async throws -> HabitCompletion
    func upsertCompletionIfNewer(_ completion: HabitCompletion) async throws
    func getActiveHabits() async throws -> [Habit]
    func getArchivedHabits() async throws -> [Habit]
    func getCompletions(for date: Date) async throws -> Set<HabitCompletion>
    func getAllCompletions(forHabitId: UUID) async throws -> Set<HabitCompletion>
    func remove(completionWithId: UUID) async throws
    func remove(habitWithId: UUID) async throws
    func archive(habitWithId: UUID) async throws
    // Widget functions
    func habitCompletionFor(date: Date) async throws -> [WidgetHabit]
}
