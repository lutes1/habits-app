//
//  LocalChallengesDataRepository.swift
//  Data
//
//  Created by Antigravity on 07.12.2025.
//

import Foundation
import SwiftData
import Domain

/// Repository for local SwiftData operations during sync for Challenges
@ModelActor
actor LocalChallengesDataRepository: LocalChallengesDataRepositoryProtocol {

    func fetchAllChallenges() throws -> [ChallengePersistenceModel] {
        let descriptor = FetchDescriptor<ChallengePersistenceModel>()
        return try modelContext.fetch(descriptor)
    }

    func fetchModifiedChallenges(since timestamp: Date?) throws -> [ChallengePersistenceModel] {
        let descriptor: FetchDescriptor<ChallengePersistenceModel>
        if let timestamp = timestamp {
            descriptor = FetchDescriptor<ChallengePersistenceModel>(
                predicate: #Predicate<ChallengePersistenceModel> { $0.updatedAt > timestamp }
            )
        } else {
            descriptor = FetchDescriptor<ChallengePersistenceModel>()
        }
        return try modelContext.fetch(descriptor)
    }

    func fetchModifiedChallengeCompletions(since timestamp: Date?) throws -> [ChallengeCompletionPersistenceModel] {
        let descriptor: FetchDescriptor<ChallengeCompletionPersistenceModel>
        if let timestamp = timestamp {
            descriptor = FetchDescriptor<ChallengeCompletionPersistenceModel>(
                predicate: #Predicate<ChallengeCompletionPersistenceModel> { $0.updatedAt > timestamp }
            )
        } else {
            descriptor = FetchDescriptor<ChallengeCompletionPersistenceModel>()
        }
        return try modelContext.fetch(descriptor)
    }

    func upsertChallenge(_ apiModel: ChallengeApiModel) throws {
        guard let challengeId = UUID(uuidString: apiModel.id) else { return }

        // Find existing challenge
        let descriptor = FetchDescriptor<ChallengePersistenceModel>(
            predicate: #Predicate<ChallengePersistenceModel> { $0.id == challengeId }
        )

        let existing = try modelContext.fetch(descriptor).first

        if let existing = existing {
            // Compare timestamps (server model is newer)
            let serverUpdatedAt = Date(iso8601WithMilliseconds: apiModel.updatedAt) ?? Date()

            if serverUpdatedAt > existing.updatedAt {
                // Server version is newer - update local
                existing.title = apiModel.title
                existing.challengeDescription = apiModel.description
                existing.reward = apiModel.reward
                existing.order = apiModel.order
                existing.days = apiModel.days
                if let isArchived = apiModel.isArchived {
                    existing.isArchived = isArchived
                }
                if let originId = apiModel.originChallengeId, let uuid = UUID(uuidString: originId) {
                    existing.originChallengeId = uuid
                }
                existing.updatedAt = serverUpdatedAt
                existing.isSoftDeleted = apiModel.isDeleted
                existing.deletedAt = apiModel.deletedAt != nil ? Date(iso8601WithMilliseconds: apiModel.deletedAt!) : nil
            }
        } else {
            // New challenge from server
            let newChallenge = apiModel.toPersistenceModel()
            modelContext.insert(newChallenge)
        }
    }

    func upsertChallengeCompletion(_ apiModel: ChallengeCompletionApiModel) throws {
        guard let completionId = UUID(uuidString: apiModel.id) else { return }

        // Find existing completion
        let descriptor = FetchDescriptor<ChallengeCompletionPersistenceModel>(
            predicate: #Predicate<ChallengeCompletionPersistenceModel> { $0.id == completionId }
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

    func deleteChallengeCompletion(byId id: String) throws {
        guard let completionId = UUID(uuidString: id) else { return }
        
        let descriptor = FetchDescriptor<ChallengeCompletionPersistenceModel>(
            predicate: #Predicate<ChallengeCompletionPersistenceModel> { $0.id == completionId }
        )
        
        if let existing = try modelContext.fetch(descriptor).first {
            modelContext.delete(existing)
        }
    }
    
    func fetchChallenge(byId id: String) throws -> ChallengePersistenceModel? {
        guard let uuid = UUID(uuidString: id) else { return nil }
        let descriptor = FetchDescriptor<ChallengePersistenceModel>(
            predicate: #Predicate<ChallengePersistenceModel> { $0.id == uuid }
        )
        return try modelContext.fetch(descriptor).first
    }
    
    func fetchChallengeCompletion(byId id: String) throws -> ChallengeCompletionPersistenceModel? {
        guard let uuid = UUID(uuidString: id) else { return nil }
        let descriptor = FetchDescriptor<ChallengeCompletionPersistenceModel>(
            predicate: #Predicate<ChallengeCompletionPersistenceModel> { $0.id == uuid }
        )
        return try modelContext.fetch(descriptor).first
    }

    func fetchChallengeCompletionsForToday() throws -> [ChallengeCompletionPersistenceModel] {
        let today = Date()
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: today)
        let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay)!
        
        let descriptor = FetchDescriptor<ChallengeCompletionPersistenceModel>(
            predicate: #Predicate<ChallengeCompletionPersistenceModel> { 
                $0.date >= startOfDay && $0.date < endOfDay && !$0.isSoftDeleted
            }
        )
        return try modelContext.fetch(descriptor)
    }

    func saveChanges() throws {
        try modelContext.save()
    }
}
