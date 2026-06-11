//
//  ChallengeApiModel.swift
//  Data
//
//  Created by Antigravity on 07.12.2025.
//

import Foundation
import Domain

/// API model for Challenge entity - used for server sync
struct ChallengeApiModel: Codable {
    let id: String
    let createdAt: String
    let updatedAt: String
    let isDeleted: Bool
    let deletedAt: String?
    let isArchived: Bool?
    let originChallengeId: String?

    let title: String
    let description: String?
    let reward: String?
    let order: Int
    let days: Int
}

extension ChallengeApiModel {
    /// Convert from persistence model to API model
    init(from persistence: ChallengePersistenceModel) {
        self.id = persistence.id.uuidString
        self.createdAt = persistence.createdAt.iso8601WithMilliseconds
        self.updatedAt = persistence.updatedAt.iso8601WithMilliseconds
        self.isDeleted = persistence.isSoftDeleted
        self.deletedAt = persistence.deletedAt?.iso8601WithMilliseconds
        self.isArchived = persistence.isArchived
        self.originChallengeId = persistence.originChallengeId?.uuidString

        self.title = persistence.title
        self.description = persistence.challengeDescription
        self.reward = persistence.reward
        self.order = persistence.order
        self.days = persistence.days
    }

    /// Convert from API model to persistence model
    func toPersistenceModel() -> ChallengePersistenceModel {
        return ChallengePersistenceModel(
            id: UUID(uuidString: id) ?? UUID(),
            title: title,
            description: description,
            reward: reward,
            createdAt: Date(iso8601WithMilliseconds: createdAt) ?? Date(),
            order: order,
            days: days,
            isArchived: isArchived ?? false,
            originChallengeId: originChallengeId.flatMap(UUID.init),
            updatedAt: Date(iso8601WithMilliseconds: updatedAt) ?? Date(),
            isSoftDeleted: isDeleted,
            deletedAt: deletedAt != nil ? Date(iso8601WithMilliseconds: deletedAt!) : nil
        )
    }
}
