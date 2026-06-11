//
//  HabitsUseCases.swift
//  Domain
//
//  Created by Petru Lutenco on 4/23/25.
//


import Foundation

public protocol HabitsUseCasesProtocol: Actor {
    func updateOrInsert(habit: Habit) async throws
    func add(completion: HabitCompletion) async throws
    func toggleCompletion(habitId: UUID, date: Date) async throws -> HabitCompletion
    func upsertCompletionIfNewer(_ completion: HabitCompletion) async throws

    func getHabits() async throws -> [Habit]
    func getHabitsForCurrentMode() async throws -> [Habit]
    func getArchivedHabits() async throws -> [Habit]
    func getCompletionsForCurrentMode() async throws -> Set<HabitCompletion>
    func getAllCompletions(forHabitId: UUID) async throws -> Set<HabitCompletion>
    func getCompletions(for date: Date) async throws -> Set<HabitCompletion>

    func remove(completionWithId: UUID) async throws
    func remove(habitWithId: UUID) async throws
    func archive(habitWithId: UUID) async throws
}

actor HabitsUseCases: HabitsUseCasesProtocol {
    
    private let _habitsRepository: HabitsRepositoryProtocol
    private let _serverSyncUseCase: ServerSyncUseCaseProtocol
    private let _appConfiguration: AppConfigurationProtocol
    private let _displayModeUseCase: DisplayModeUseCaseProtocol
    
    init(
        habitsRepository: HabitsRepositoryProtocol,
        serverSyncUseCase: ServerSyncUseCaseProtocol,
        appConfiguration: AppConfigurationProtocol,
        displayModeUseCase: DisplayModeUseCaseProtocol
    ) {
        _habitsRepository = habitsRepository
        _serverSyncUseCase = serverSyncUseCase
        _appConfiguration = appConfiguration
        _displayModeUseCase = displayModeUseCase
    }
    
    func getHabits() async throws -> [Habit] {
        try await _habitsRepository.getActiveHabits()
    }

    func getArchivedHabits() async throws -> [Habit] {
        try await _habitsRepository.getArchivedHabits()
    }
    
    func getHabitsForCurrentMode() async throws -> [Habit] {
        let allHabits = try await getHabits()
        let targetDate = await _displayModeUseCase.getTargetDate()
        let weekday = Weekday(from: targetDate)
        
        return allHabits
            .filter { $0.activeDays.contains(weekday) }
            .sorted { $0.order < $1.order }
    }
    
    func getCompletionsForCurrentMode() async throws -> Set<HabitCompletion> {
        let targetDate = await _displayModeUseCase.getTargetDate()
        return try await getCompletions(for: targetDate)
    }
    
    func getAllCompletions(forHabitId habitId: UUID) async throws -> Set<HabitCompletion> {
        try await _habitsRepository.getAllCompletions(forHabitId: habitId)
    }
    
    func getCompletions(for date: Date) async throws -> Set<HabitCompletion> {
        try await _habitsRepository.getCompletions(for: date)
    }
    
    func updateOrInsert(habit: Habit) async throws {
        try await _habitsRepository.updateOrInsert(habit: habit)
        await _triggerLocalChangesPushSyncIfEnabled()
    }
    
    func add(completion: HabitCompletion) async throws {
        try await _habitsRepository.add(completion: completion)
        await _triggerLocalChangesPushSyncIfEnabled()
    }

    func toggleCompletion(habitId: UUID, date: Date) async throws -> HabitCompletion {
        let result = try await _habitsRepository.toggleCompletion(habitId: habitId, date: date)
        await _triggerLocalChangesPushSyncIfEnabled()
        return result
    }

    func upsertCompletionIfNewer(_ completion: HabitCompletion) async throws {
        try await _habitsRepository.upsertCompletionIfNewer(completion)
        await _triggerLocalChangesPushSyncIfEnabled()
    }

    func remove(completionWithId completionId: UUID) async throws {
        try await _habitsRepository.remove(completionWithId: completionId)
        await _triggerLocalChangesPushSyncIfEnabled()
    }
    
    func remove(habitWithId habitId: UUID) async throws {
        try await _habitsRepository.remove(habitWithId: habitId)
        await _triggerLocalChangesPushSyncIfEnabled()
    }

    func archive(habitWithId habitId: UUID) async throws {
        try await _habitsRepository.archive(habitWithId: habitId)
        await _triggerLocalChangesPushSyncIfEnabled()
    }
    
    private func _triggerLocalChangesPushSyncIfEnabled() async {
        if _appConfiguration.isEnabled(.remoteSync) {
            await _serverSyncUseCase.triggerLocalChangesPushSync()
        }
    }
}
