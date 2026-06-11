//
//  ChallengePersistenceModel.swift
//  Data
//
//  Created by AI on 22.04.2025.
//

import Foundation
import SwiftData
import Domain

@Model
class ChallengePersistenceModel : Identifiable {

    var id: UUID = UUID()
    var title: String = ""
    var challengeDescription: String?
    var reward: String?
    var createdAt: Date = Date()
    var order: Int = 0
    var days: Int = 0
    var isArchived: Bool = false
    var originChallengeId: UUID?

    // Sync fields
    var updatedAt: Date = Date()
    var isSoftDeleted: Bool = false
    var deletedAt: Date? = nil

    init(
        id: UUID = UUID(),
        title: String = "",
        description: String? = nil,
        reward: String? = nil,
        createdAt: Date = Date(),
        order: Int = 0,
        days: Int = 0,
        isArchived: Bool = false,
        originChallengeId: UUID? = nil,
        updatedAt: Date = Date(),
        isSoftDeleted: Bool = false,
        deletedAt: Date? = nil
    ) {
        self.id = id
        self.title = title
        self.challengeDescription = description
        self.reward = reward
        self.createdAt = createdAt
        self.order = order
        self.days = days
        self.isArchived = isArchived
        self.originChallengeId = originChallengeId
        self.updatedAt = updatedAt
        self.isSoftDeleted = isSoftDeleted
        self.deletedAt = deletedAt
    }
}

extension ChallengePersistenceModel {
    var domainModel: Challenge {
        return .init(
            id: id,
            title: title,
            description: challengeDescription,
            reward: reward,
            createdAt: createdAt,
            updatedAt: updatedAt,
            order: order,
            days: days,
            isArchived: isArchived,
            originChallengeId: originChallengeId
        )
    }
    
    convenience init (domainModel: Challenge) {
        self.init(
            id: domainModel.id,
            title: domainModel.title,
            description: domainModel.description,
            reward: domainModel.reward,
            createdAt: domainModel.createdAt,
            order: domainModel.order,
            days: domainModel.days,
            isArchived: domainModel.isArchived,
            originChallengeId: domainModel.originChallengeId,
            updatedAt: domainModel.updatedAt,
            isSoftDeleted: false,
            deletedAt: nil
        )
    }
}
