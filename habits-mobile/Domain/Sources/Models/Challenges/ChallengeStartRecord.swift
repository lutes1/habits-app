//
//  ChallengeStartRecord.swift
//  Domain
//
//  Created by AI on 08.02.2026.
//

import Foundation

public enum ChallengeStartRecordType: String, Codable, Sendable {
    case restarted
}

public struct ChallengeStartRecord: Identifiable, Equatable, Sendable {
    public let id: UUID
    public let challengeId: UUID
    public let date: Date
    public let type: ChallengeStartRecordType
    public let updatedAt: Date
    
    public init(
        id: UUID,
        challengeId: UUID,
        date: Date,
        type: ChallengeStartRecordType,
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.challengeId = challengeId
        self.date = date
        self.type = type
        self.updatedAt = updatedAt
    }
}
