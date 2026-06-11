//
//  LocalHabitsDataRepository.swift
//  Data
//
//  Created by Claude Code on 20.11.2025.
//

import Foundation
import SwiftData
import Domain

/// Repository for local SwiftData operations during sync
@ModelActor
actor LocalHabitsDataRepository: LocalHabitsDataRepositoryProtocol {

    func fetchHabitsForToday() throws -> [HabitPersistenceModel] {
        // Fetch all habits and filter in memory because activeDays is stored as Data
        let descriptor = FetchDescriptor<HabitPersistenceModel>()
        let allHabits = try modelContext.fetch(descriptor)
        
        let todayWeekday = Weekday(from: Date())
        
        return allHabits.filter { habit in
            guard !habit.isSoftDeleted, !habit.isArchived else { return false }
            // Decode activeDays
            if let decoded = try? JSONDecoder().decode([Weekday].self, from: habit.activeDaysRaw) {
                return decoded.contains(todayWeekday)
            }
            return false
        }
    }
    
    func fetchCompletionsForToday() throws -> [HabitCompletionPersistenceModel] {
        let today = Date()
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: today)
        let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay)!
        
        let descriptor = FetchDescriptor<HabitCompletionPersistenceModel>(
            predicate: #Predicate<HabitCompletionPersistenceModel> { 
                $0.date >= startOfDay && $0.date < endOfDay && !$0.isSoftDeleted
            }
        )
        return try modelContext.fetch(descriptor)
    }

    func fetchAllHabits() throws -> [HabitPersistenceModel] {
        let descriptor = FetchDescriptor<HabitPersistenceModel>()
        return try modelContext.fetch(descriptor)
    }

    func fetchModifiedHabits(since: Date?) throws -> [HabitPersistenceModel] {
        let descriptor: FetchDescriptor<HabitPersistenceModel>
        if let since = since {
            descriptor = FetchDescriptor<HabitPersistenceModel>(
                predicate: #Predicate<HabitPersistenceModel> { $0.updatedAt > since }
            )
        } else {
            descriptor = FetchDescriptor<HabitPersistenceModel>()
        }
        return try modelContext.fetch(descriptor)
    }

    func fetchAllCompletions() throws -> [HabitCompletionPersistenceModel] {
        let descriptor = FetchDescriptor<HabitCompletionPersistenceModel>()
        return try modelContext.fetch(descriptor)
    }

    func fetchModifiedCompletions(since: Date?) throws -> [HabitCompletionPersistenceModel] {
        let descriptor: FetchDescriptor<HabitCompletionPersistenceModel>
        if let since = since {
            descriptor = FetchDescriptor<HabitCompletionPersistenceModel>(
                predicate: #Predicate<HabitCompletionPersistenceModel> { $0.updatedAt > since }
            )
        } else {
            descriptor = FetchDescriptor<HabitCompletionPersistenceModel>()
        }
        return try modelContext.fetch(descriptor)
    }

    func upsertHabit(_ apiModel: HabitApiModel) throws {
        guard let habitId = UUID(uuidString: apiModel.id) else { return }

        // Find existing habit
        let descriptor = FetchDescriptor<HabitPersistenceModel>(
            predicate: #Predicate<HabitPersistenceModel> { $0.id == habitId }
        )

        let existing = try modelContext.fetch(descriptor).first

        if let existing = existing {
            // Compare timestamps (server model is newer)
            let serverUpdatedAt = Date(iso8601WithMilliseconds: apiModel.updatedAt) ?? Date()

            if serverUpdatedAt > existing.updatedAt {
                // Server version is newer - update local
                existing.title = apiModel.title
                existing.habitDescription = apiModel.description
                existing.order = apiModel.order
                existing.updatedAt = serverUpdatedAt
                existing.isSoftDeleted = apiModel.isDeleted
                existing.deletedAt = apiModel.deletedAt != nil ? Date(iso8601WithMilliseconds: apiModel.deletedAt!) : nil
                if let isArchived = apiModel.isArchived {
                    existing.isArchived = isArchived
                }

                // Update activeDays
                let weekdayArray = apiModel.activeDays.compactMap { Weekday(rawValue: $0) }
                existing.activeDaysRaw = (try? JSONEncoder().encode(weekdayArray)) ?? Data()
            }
        } else {
            // New habit from server
            let newHabit = apiModel.toPersistenceModel()
            modelContext.insert(newHabit)
        }
    }

    func upsertCompletion(_ apiModel: HabitCompletionApiModel) throws {
        guard let completionId = UUID(uuidString: apiModel.id) else { return }

        // Find existing completion
        let descriptor = FetchDescriptor<HabitCompletionPersistenceModel>(
            predicate: #Predicate<HabitCompletionPersistenceModel> { $0.id == completionId }
        )

        let existing = try modelContext.fetch(descriptor).first

        if let existing = existing {
            // Compare timestamps
            let serverUpdatedAt = Date(iso8601WithMilliseconds: apiModel.updatedAt) ?? Date()

            if serverUpdatedAt > existing.updatedAt {
                // Server version is newer - update local
                existing.isCompleted = apiModel.isCompleted
                existing.updatedAt = serverUpdatedAt
                existing.isSoftDeleted = apiModel.isDeleted
                existing.deletedAt = apiModel.deletedAt != nil ? Date(iso8601WithMilliseconds: apiModel.deletedAt!) : nil
            }
        } else {
            // New completion from server
            let newCompletion = apiModel.toPersistenceModel()
            modelContext.insert(newCompletion)
        }
    }

    func deleteCompletion(byId id: String) throws {
        guard let completionId = UUID(uuidString: id) else { return }
        
        let descriptor = FetchDescriptor<HabitCompletionPersistenceModel>(
            predicate: #Predicate<HabitCompletionPersistenceModel> { $0.id == completionId }
        )
        
        if let existing = try modelContext.fetch(descriptor).first {
            modelContext.delete(existing)
        }
    }

    func saveChanges() throws {
        try modelContext.save()
    }
}
