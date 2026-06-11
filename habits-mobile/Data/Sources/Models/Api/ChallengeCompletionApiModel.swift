//
//  ChallengeCompletionApiModel.swift
//  Data
//
//  Created by Antigravity on 07.12.2025.
//

import Foundation

/// API model for ChallengeCompletion entity - used for server sync
struct ChallengeCompletionApiModel: Codable {
    let id: String
    let createdAt: String
    let updatedAt: String
    let isDeleted: Bool
    let deletedAt: String?

    let challengeId: String
    let date: String // YYYY-MM-DD format
    let isCompleted: Bool
}

extension ChallengeCompletionApiModel {
    /// Convert from persistence model to API model
    init(from persistence: ChallengeCompletionPersistenceModel) {
        self.id = persistence.id.uuidString
        // Use updatedAt for createdAt since we don't store createdAt for completions
        self.createdAt = persistence.updatedAt.iso8601WithMilliseconds
        self.updatedAt = persistence.updatedAt.iso8601WithMilliseconds
        self.isDeleted = persistence.isSoftDeleted
        self.deletedAt = persistence.deletedAt?.iso8601WithMilliseconds

        self.challengeId = persistence.challengeId.uuidString
        self.date = persistence.date.yyyyMMdd
        self.isCompleted = persistence.isCompleted
    }

    /// Convert from API model to persistence model
    func toPersistenceModel() -> ChallengeCompletionPersistenceModel {
        return ChallengeCompletionPersistenceModel(
            id: UUID(uuidString: id) ?? UUID(),
            challengeId: UUID(uuidString: challengeId) ?? UUID(),
            date: Date(yyyyMMdd: date) ?? Date(),
            isCompleted: isCompleted,
            updatedAt: Date(iso8601WithMilliseconds: updatedAt) ?? Date(),
            isSoftDeleted: isDeleted,
            deletedAt: deletedAt != nil ? Date(iso8601WithMilliseconds: deletedAt!) : nil
        )
    }
}
