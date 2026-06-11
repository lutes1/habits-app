//
//  ChallengeCompletion.swift
//  Domain
//
//  Created by AI on 22.04.2025.
//

import Foundation

public struct ChallengeCompletion: Identifiable, Equatable, Hashable, Sendable {
    public let id: UUID
    public let challengeId: UUID
    public let date: Date
    public let isCompleted: Bool
    public let updatedAt: Date
    
    public init(id: UUID, challengeId: UUID, date: Date, isCompleted: Bool = true, updatedAt: Date = Date()) {
        self.id = id
        self.challengeId = challengeId
        self.date = date
        self.isCompleted = isCompleted
        self.updatedAt = updatedAt
    }
    
    public func clonedWith(isCompleted: Bool) -> ChallengeCompletion {
        ChallengeCompletion(
            id: self.id,
            challengeId: self.challengeId,
            date: self.date,
            isCompleted: isCompleted,
            updatedAt: self.updatedAt
        )
    }
}
