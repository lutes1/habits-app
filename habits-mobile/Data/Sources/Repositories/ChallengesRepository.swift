//
//  ChallengesRepository.swift
//  Data
//
//  Created by AI on 22.04.2025.
//

import Foundation
import SwiftData
import Domain

@ModelActor
actor ChallengesRepository: ChallengesRepositoryProtocol {
    
    func add(completion: ChallengeCompletion) async throws {
        modelContext.insert(ChallengeCompletionPersistenceModel(domainModel: completion))
        try modelContext.save()
    }

    func addStartRecord(_ record: ChallengeStartRecord) async throws {
        modelContext.insert(ChallengeStartRecordPersistenceModel(domainModel: record))
        try modelContext.save()
    }

    func toggleCompletion(challengeId: UUID, date: Date) async throws -> ChallengeCompletion {
        let (startOfDay, endOfDay) = getDayBounds(for: date)
        guard let endOfDay = endOfDay else {
            throw NSError(domain: "ChallengesRepository", code: -1, userInfo: [NSLocalizedDescriptionKey: "Invalid date"])
        }

        // Find existing completion for this challenge on this date
        let descriptor = FetchDescriptor<ChallengeCompletionPersistenceModel>(
            predicate: #Predicate<ChallengeCompletionPersistenceModel> {
                $0.challengeId == challengeId && $0.date >= startOfDay && $0.date < endOfDay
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
            let newCompletion = ChallengeCompletion(
                id: UUID(),
                challengeId: challengeId,
                date: date,
                isCompleted: true,
                updatedAt: Date()
            )
            modelContext.insert(ChallengeCompletionPersistenceModel(domainModel: newCompletion))
            try modelContext.save()
            return newCompletion
        }
    }

    func upsertCompletionIfNewer(_ completion: ChallengeCompletion) async throws {
        let (startOfDay, endOfDay) = getDayBounds(for: completion.date)
        guard let endOfDay = endOfDay else {
            return
        }

        let completionChallengeId = completion.challengeId

        // Find existing completion for this challenge on this date
        let descriptor = FetchDescriptor<ChallengeCompletionPersistenceModel>(
            predicate: #Predicate<ChallengeCompletionPersistenceModel> {
                $0.challengeId == completionChallengeId && $0.date >= startOfDay && $0.date < endOfDay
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
            modelContext.insert(ChallengeCompletionPersistenceModel(domainModel: completion))
            try modelContext.save()
        }
    }
    
    func updateOrInsert(challenge: Challenge) async throws {
        let challengeId = challenge.id

        // Check if challenge already exists
        let descriptor = FetchDescriptor<ChallengePersistenceModel>(
            predicate: #Predicate<ChallengePersistenceModel> {
                $0.id == challengeId
            }
        )

        let existingChallenges = try modelContext.fetch(descriptor)

        if let existing = existingChallenges.first {
            // Update existing challenge
            existing.title = challenge.title
            existing.challengeDescription = challenge.description
            existing.reward = challenge.reward
            existing.order = challenge.order
            existing.days = challenge.days
            existing.updatedAt = Date()
            existing.originChallengeId = challenge.originChallengeId
            // Preserve isArchived, isDeleted and deletedAt (soft delete state)
        } else {
            // Insert new challenge
            modelContext.insert(ChallengePersistenceModel(domainModel: challenge))
        }

        try modelContext.save()
    }
    
    func getChallenges() async throws -> [Challenge] {
        let descriptor = FetchDescriptor<ChallengePersistenceModel>(
            predicate: #Predicate<ChallengePersistenceModel> { $0.isSoftDeleted == false && $0.isArchived == false }
        )
        let challenges = try modelContext.fetch(descriptor)
        if challenges.isEmpty {
            return []
        }

        let challengeIds = challenges.map(\.id)
        let completionsDescriptor = FetchDescriptor<ChallengeCompletionPersistenceModel>(
            predicate: #Predicate<ChallengeCompletionPersistenceModel> {
                challengeIds.contains($0.challengeId) && $0.isSoftDeleted == false
            }
        )
        let completions = try modelContext.fetch(completionsDescriptor)
        let completionsByChallenge = Dictionary(grouping: completions, by: \.challengeId)
        let startDatesByChallenge = try _latestStartDates(for: challengeIds)

        return challenges.map { challenge in
            let relatedCompletions = completionsByChallenge[challenge.id] ?? []
            let startDate = startDatesByChallenge[challenge.id] ?? challenge.createdAt
            let state = _computeState(for: challenge, completions: relatedCompletions, startDate: startDate)
            return Challenge(
                id: challenge.id,
                title: challenge.title,
                description: challenge.challengeDescription,
                reward: challenge.reward,
                createdAt: startDate,
                updatedAt: challenge.updatedAt,
                order: challenge.order,
                days: challenge.days,
                state: state,
                isArchived: challenge.isArchived,
                originChallengeId: challenge.originChallengeId
            )
        }
    }

    func getArchivedChallenges() async throws -> [Challenge] {
        let descriptor = FetchDescriptor<ChallengePersistenceModel>(
            predicate: #Predicate<ChallengePersistenceModel> { $0.isSoftDeleted == false && $0.isArchived == true }
        )
        let challenges = try modelContext.fetch(descriptor)
        if challenges.isEmpty {
            return []
        }

        let challengeIds = challenges.map(\.id)
        let completionsDescriptor = FetchDescriptor<ChallengeCompletionPersistenceModel>(
            predicate: #Predicate<ChallengeCompletionPersistenceModel> {
                challengeIds.contains($0.challengeId) && $0.isSoftDeleted == false
            }
        )
        let completions = try modelContext.fetch(completionsDescriptor)
        let completionsByChallenge = Dictionary(grouping: completions, by: \.challengeId)
        let startDatesByChallenge = try _latestStartDates(for: challengeIds)

        return challenges.map { challenge in
            let relatedCompletions = completionsByChallenge[challenge.id] ?? []
            let startDate = startDatesByChallenge[challenge.id] ?? challenge.createdAt
            let state = _computeState(for: challenge, completions: relatedCompletions, startDate: startDate)
            return Challenge(
                id: challenge.id,
                title: challenge.title,
                description: challenge.challengeDescription,
                reward: challenge.reward,
                createdAt: startDate,
                updatedAt: challenge.updatedAt,
                order: challenge.order,
                days: challenge.days,
                state: state,
                isArchived: challenge.isArchived,
                originChallengeId: challenge.originChallengeId
            )
        }
    }

    func archive(challengeWithId challengeId: UUID) async throws {
        let descriptor = FetchDescriptor<ChallengePersistenceModel>(
            predicate: #Predicate<ChallengePersistenceModel> { $0.id == challengeId }
        )

        if let challenge = try modelContext.fetch(descriptor).first {
            challenge.isArchived = true
            challenge.updatedAt = Date()

            let completionsDescriptor = FetchDescriptor<ChallengeCompletionPersistenceModel>(
                predicate: #Predicate<ChallengeCompletionPersistenceModel> { $0.challengeId == challengeId }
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
    
    func getCompletions(for date: Date) async throws -> Set<ChallengeCompletion> {
        let (startOfDay, endOfDay) = getDayBounds(for: date)
        guard let endOfDay = endOfDay else {
            return []
        }

        let descriptor = FetchDescriptor<ChallengeCompletionPersistenceModel>(
            predicate: #Predicate<ChallengeCompletionPersistenceModel> {
                $0.date >= startOfDay && $0.date < endOfDay && $0.isSoftDeleted == false
            }
        )

        let completions = try modelContext.fetch(descriptor)
        return Set(completions.map(\.domainModel))
    }
    
    func getAllCompletions(forChallengeId challengeId: UUID) async throws -> Set<Domain.ChallengeCompletion> {
        let descriptor = FetchDescriptor<ChallengeCompletionPersistenceModel>(
            predicate: #Predicate<ChallengeCompletionPersistenceModel> {
                $0.challengeId == challengeId && $0.isSoftDeleted == false
            }
        )
        
        let completions = try modelContext.fetch(descriptor)
        return Set(completions.map(\.domainModel))
    }
    
    func remove(challengeWithId challengeId: UUID) async throws {
        let descriptor = FetchDescriptor<ChallengePersistenceModel>(
            predicate: #Predicate<ChallengePersistenceModel> { $0.id == challengeId }
        )
        
        if let challenge = try modelContext.fetch(descriptor).first {
            challenge.isSoftDeleted = true
            challenge.deletedAt = Date()
            challenge.updatedAt = Date()
            
            // Soft delete related completions
            let completionsDescriptor = FetchDescriptor<ChallengeCompletionPersistenceModel>(
                predicate: #Predicate<ChallengeCompletionPersistenceModel> { $0.challengeId == challengeId }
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
        let descriptor = FetchDescriptor<ChallengeCompletionPersistenceModel>(
            predicate: #Predicate<ChallengeCompletionPersistenceModel> { $0.id == completionId }
        )
        
        if let completion = try modelContext.fetch(descriptor).first {
            completion.isSoftDeleted = true
            completion.deletedAt = Date()
            completion.updatedAt = Date()
            
            try modelContext.save()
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

    private func _computeState(
        for challenge: ChallengePersistenceModel,
        completions: [ChallengeCompletionPersistenceModel],
        startDate: Date
    ) -> ChallengeState {
        let calendar = Calendar.current
        let completedDates = Set(
            completions
                .filter { $0.isCompleted }
                .map { calendar.startOfDay(for: $0.date) }
        )

        if _isCompletedChallenge(challenge, startDate: startDate, completedDates: completedDates, calendar: calendar) {
            return .completed
        }

        let todayStart = calendar.startOfDay(for: Date())
        let createdStart = calendar.startOfDay(for: startDate)
        guard challenge.days > 0,
              let lastRequiredDate = calendar.date(byAdding: .day, value: challenge.days - 1, to: createdStart)
        else {
            return .created
        }

        if todayStart > lastRequiredDate {
            let hasMissingInWindow = _hasMissingDays(
                from: createdStart,
                to: lastRequiredDate,
                totalDays: challenge.days,
                completedDates: completedDates,
                calendar: calendar
            )
            return hasMissingInWindow ? .failed : .completed
        }

        if let yesterday = calendar.date(byAdding: .day, value: -1, to: todayStart) {
            let pastEnd = min(yesterday, lastRequiredDate)
            let hasMissingPast = _hasMissingDays(
                from: createdStart,
                to: pastEnd,
                totalDays: challenge.days,
                completedDates: completedDates,
                calendar: calendar
            )
            if hasMissingPast {
                return .pendingFailure
            }
        }

        if calendar.isDate(todayStart, inSameDayAs: lastRequiredDate) {
            let allPreviousDaysCompleted = (0..<(challenge.days - 1)).allSatisfy { dayOffset in
                guard let date = calendar.date(byAdding: .day, value: dayOffset, to: createdStart) else {
                    return false
                }
                return completedDates.contains(date)
            }
            if allPreviousDaysCompleted && completedDates.contains(todayStart) == false {
                return .pendingCompletion
            }
        }

        return .created
    }

    private func _isCompletedChallenge(
        _ challenge: ChallengePersistenceModel,
        startDate: Date,
        completedDates: Set<Date>,
        calendar: Calendar
    ) -> Bool {
        guard challenge.days > 0 else {
            return false
        }

        let createdStart = calendar.startOfDay(for: startDate)
        guard let lastRequiredDate = calendar.date(byAdding: .day, value: challenge.days - 1, to: createdStart) else {
            return false
        }

        if completedDates.contains(createdStart) == false || completedDates.contains(lastRequiredDate) == false {
            return false
        }

        var currentDate = createdStart
        for _ in 0..<challenge.days {
            if completedDates.contains(currentDate) == false {
                return false
            }
            guard let nextDate = calendar.date(byAdding: .day, value: 1, to: currentDate) else {
                return false
            }
            currentDate = nextDate
        }

        return true
    }

    private func _hasMissingDays(
        from startDate: Date,
        to endDate: Date,
        totalDays: Int,
        completedDates: Set<Date>,
        calendar: Calendar
    ) -> Bool {
        guard totalDays > 0 else {
            return false
        }

        if endDate < startDate {
            return false
        }

        for dayOffset in 0..<totalDays {
            guard let date = calendar.date(byAdding: .day, value: dayOffset, to: startDate) else {
                continue
            }
            if date > endDate {
                return false
            }
            if completedDates.contains(date) == false {
                return true
            }
        }

        return false
    }

    private func _latestStartDates(for challengeIds: [UUID]) throws -> [UUID: Date] {
        guard challengeIds.isEmpty == false else {
            return [:]
        }

        let descriptor = FetchDescriptor<ChallengeStartRecordPersistenceModel>(
            predicate: #Predicate<ChallengeStartRecordPersistenceModel> {
                challengeIds.contains($0.challengeId) && $0.isSoftDeleted == false
            }
        )
        let records = try modelContext.fetch(descriptor)

        var latestByChallenge: [UUID: Date] = [:]
        for record in records {
            if let existing = latestByChallenge[record.challengeId] {
                if record.date > existing {
                    latestByChallenge[record.challengeId] = record.date
                }
            } else {
                latestByChallenge[record.challengeId] = record.date
            }
        }

        return latestByChallenge
    }
}
