//
//  HabitsRepository.swift
//  Data
//
//  Created by Petru Lutenco on 4/23/25.
//

import Foundation
import SwiftData
import Domain

@ModelActor
actor HabitsRepository : HabitsRepositoryProtocol {
    
    func add(completion: HabitCompletion) async throws {
        modelContext.insert(HabitCompletionPersistenceModel(domainModel: completion))
        try modelContext.save()
    }

    func toggleCompletion(habitId: UUID, date: Date) async throws -> HabitCompletion {
        let (startOfDay, endOfDay) = getDayBounds(for: date)
        guard let endOfDay = endOfDay else {
            throw NSError(domain: "HabitsRepository", code: -1, userInfo: [NSLocalizedDescriptionKey: "Invalid date"])
        }

        // Find existing completion for this habit on this date
        let descriptor = FetchDescriptor<HabitCompletionPersistenceModel>(
            predicate: #Predicate<HabitCompletionPersistenceModel> {
                $0.habitId == habitId && $0.date >= startOfDay && $0.date < endOfDay
            }
        )

        let existingCompletions = try modelContext.fetch(descriptor)

        if let existing = existingCompletions.first {
            // Toggle existing completion
            existing.isCompleted.toggle()
            existing.updatedAt = Date()
            try modelContext.save()
            return existing.domainModel
        } else {
            // Create new completion
            let newCompletion = HabitCompletion(
                id: UUID(),
                habitId: habitId,
                date: date,
                isCompleted: true,
                updatedAt: Date()
            )
            modelContext.insert(HabitCompletionPersistenceModel(domainModel: newCompletion))
            try modelContext.save()
            return newCompletion
        }
    }

    func upsertCompletionIfNewer(_ completion: HabitCompletion) async throws {
        let (startOfDay, endOfDay) = getDayBounds(for: completion.date)
        guard let endOfDay = endOfDay else {
            return
        }

        let completionHabitId = completion.habitId

        // Find existing completion for this habit on this date
        let descriptor = FetchDescriptor<HabitCompletionPersistenceModel>(
            predicate: #Predicate<HabitCompletionPersistenceModel> {
                $0.habitId == completionHabitId && $0.date >= startOfDay && $0.date < endOfDay
            }
        )

        let existingCompletions = try modelContext.fetch(descriptor)

        if let existing = existingCompletions.first {
            // Only update if incoming completion is newer
            if completion.updatedAt > existing.updatedAt {
                existing.isCompleted = completion.isCompleted
                existing.updatedAt = completion.updatedAt
                try modelContext.save()
            }
        } else {
            // No existing completion, insert new one
            modelContext.insert(HabitCompletionPersistenceModel(domainModel: completion))
            try modelContext.save()
        }
    }
    
    func updateOrInsert(habit: Habit) async throws {
        let habitId = habit.id

        // Check if habit already exists
        let descriptor = FetchDescriptor<HabitPersistenceModel>(
            predicate: #Predicate<HabitPersistenceModel> {
                $0.id == habitId
            }
        )

        let existingHabits = try modelContext.fetch(descriptor)

        if let existing = existingHabits.first {
            // Update existing habit
            existing.title = habit.title
            existing.habitDescription = habit.description
            existing.order = habit.order
            // TODO: THIS NEEDS REVISION
            existing.activeDaysRaw = (try? JSONEncoder().encode(habit.activeDays)) ?? Data()
            existing.updatedAt = Date()
            // Preserve isDeleted and deletedAt (soft delete state)
            // Preserve isArchived state
            // Note: progressDefinition and challenge are not synced via watch connectivity
        } else {
            // Insert new habit
            modelContext.insert(HabitPersistenceModel(domainModel: habit))
        }

        try modelContext.save()
    }
    
    func getActiveHabits() async throws -> [Habit] {
        let descriptor = FetchDescriptor<HabitPersistenceModel>(
            predicate: #Predicate<HabitPersistenceModel> { $0.isSoftDeleted == false && $0.isArchived == false }
        )
        let habits = try modelContext.fetch(descriptor)
        return habits.map(\.domainModel)
    }

    func getArchivedHabits() async throws -> [Habit] {
        let descriptor = FetchDescriptor<HabitPersistenceModel>(
            predicate: #Predicate<HabitPersistenceModel> { $0.isSoftDeleted == false && $0.isArchived == true }
        )
        let habits = try modelContext.fetch(descriptor)
        return habits.map(\.domainModel)
    }
    
    func getCompletions(for date: Date) async throws -> Set<HabitCompletion> {
        let (startOfDay, endOfDay) = getDayBounds(for: date)
        guard let endOfDay = endOfDay else {
            return []
        }

        let descriptor = FetchDescriptor<HabitCompletionPersistenceModel>(
            predicate: #Predicate<HabitCompletionPersistenceModel> {
                $0.date >= startOfDay && $0.date < endOfDay && $0.isSoftDeleted == false
            }
        )

        let completions = try modelContext.fetch(descriptor)
        return Set(completions.map(\.domainModel))
    }
    
    func getAllCompletions(forHabitId habitId: UUID) async throws -> Set<Domain.HabitCompletion> {
        let descriptor = FetchDescriptor<HabitCompletionPersistenceModel>(
            predicate: #Predicate<HabitCompletionPersistenceModel> {
                $0.habitId == habitId && $0.isSoftDeleted == false
            }
        )
        
        let completions = try modelContext.fetch(descriptor)
        return Set(completions.map(\.domainModel))
    }
    
    func remove(habitWithId habitId: UUID) async throws {
        let descriptor = FetchDescriptor<HabitPersistenceModel>(
            predicate: #Predicate<HabitPersistenceModel> { $0.id == habitId }
        )
        
        if let habit = try modelContext.fetch(descriptor).first {
            habit.isSoftDeleted = true
            habit.deletedAt = Date()
            habit.updatedAt = Date()
            
            // Soft delete related completions
            let completionsDescriptor = FetchDescriptor<HabitCompletionPersistenceModel>(
                predicate: #Predicate<HabitCompletionPersistenceModel> { $0.habitId == habitId }
            )
            let completions = try modelContext.fetch(completionsDescriptor)
            for completion in completions {
                completion.isSoftDeleted = true
                completion.deletedAt = Date()
                completion.updatedAt = Date()
            }
            
            try modelContext.save()
        }
    }

    func archive(habitWithId habitId: UUID) async throws {
        let descriptor = FetchDescriptor<HabitPersistenceModel>(
            predicate: #Predicate<HabitPersistenceModel> { $0.id == habitId }
        )

        if let habit = try modelContext.fetch(descriptor).first {
            habit.isArchived = true
            habit.updatedAt = Date()

            let completionsDescriptor = FetchDescriptor<HabitCompletionPersistenceModel>(
                predicate: #Predicate<HabitCompletionPersistenceModel> { $0.habitId == habitId }
            )
            let completions = try modelContext.fetch(completionsDescriptor)
            for completion in completions {
                completion.isSoftDeleted = true
                completion.deletedAt = Date()
                completion.updatedAt = Date()
            }

            try modelContext.save()
        }
    }
    
    func remove(completionWithId completionId: UUID) async throws {
        let descriptor = FetchDescriptor<HabitCompletionPersistenceModel>(
            predicate: #Predicate<HabitCompletionPersistenceModel> { $0.id == completionId }
        )
        
        if let completion = try modelContext.fetch(descriptor).first {
            completion.isSoftDeleted = true
            completion.deletedAt = Date()
            completion.updatedAt = Date()
            
            try modelContext.save()
        }
    }
    
    func habitCompletionFor(date: Date) async throws -> [WidgetHabit] {
        let allHabits = try await getActiveHabits()
        let completions = try await getCompletions(for: date)

        // Filter habits to only those active on the given date
        let weekday = Weekday(from: date)
        let habitsActiveOnDate = allHabits.filter { $0.activeDays.contains(weekday) }

        return habitsActiveOnDate.map { habit in
            WidgetHabit(
                habit: habit,
                completion: completions.first { completion in
                    completion.habitId == habit.id
                }
            )
        }
    }
    
    private func getDayBounds(for date: Date) -> (Date, Date?) {
        let calendar = Calendar.current
        let startOfDayLocal = calendar.startOfDay(for: date)
        guard let endOfDayLocal = calendar.date(byAdding: .day, value: 1, to: startOfDayLocal) else {
            return (startOfDayLocal, nil)
        }

        let utcTimeZone = TimeZone(abbreviation: "UTC")!
        let utcCalendar = Calendar(identifier: calendar.identifier)
        var utcCalendarWithTimeZone = utcCalendar
        utcCalendarWithTimeZone.timeZone = utcTimeZone

        let startOfDayUTC = utcCalendarWithTimeZone.date(from: calendar.dateComponents(in: utcTimeZone, from: startOfDayLocal))!
        let endOfDayUTC = utcCalendarWithTimeZone.date(from: calendar.dateComponents(in: utcTimeZone, from: endOfDayLocal))!

        return (startOfDayUTC, endOfDayUTC)
    }
}
