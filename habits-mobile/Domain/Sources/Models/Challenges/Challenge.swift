//
//  Challenge.swift
//  Domain
//
//  Created by AI on 22.04.2025.
//

import Foundation

public struct Challenge: Identifiable, Equatable, Sendable {
    public let id: UUID
    public let title: String
    public let description: String?
    public let reward: String?
    public let createdAt: Date
    public let updatedAt: Date
    public let order: Int
    public let days: Int
    public let state: ChallengeState
    public let isArchived: Bool
    public let originChallengeId: UUID?
    
    public init(
        id: UUID,
        title: String,
        description: String? = nil,
        reward: String? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        order: Int = 0,
        days: Int,
        state: ChallengeState = .created,
        isArchived: Bool = false,
        originChallengeId: UUID? = nil
    ) {
        self.id = id
        self.title = title
        self.description = description
        self.reward = reward
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.order = order
        self.days = days
        self.state = state
        self.isArchived = isArchived
        self.originChallengeId = originChallengeId
    }
    
    public func clonedWith(
        id: UUID? = nil,
        title: String? = nil,
        description: String?? = nil,
        reward: String?? = nil,
        createdAt: Date? = nil,
        updatedAt: Date? = nil,
        order: Int? = nil,
        days: Int? = nil,
        state: ChallengeState? = nil,
        isArchived: Bool? = nil,
        originChallengeId: UUID?? = nil
    ) -> Challenge {
        .init(
            id: id ?? self.id,
            title: title ?? self.title,
            description: description ?? self.description,
            reward: reward ?? self.reward,
            createdAt: createdAt ?? self.createdAt,
            updatedAt: updatedAt ?? self.updatedAt,
            order: order ?? self.order,
            days: days ?? self.days,
            state: state ?? self.state,
            isArchived: isArchived ?? self.isArchived,
            originChallengeId: originChallengeId ?? self.originChallengeId
        )
    }
}
