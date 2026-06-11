//
//  ChallengeCompletionPersistenceModel.swift
//  Data
//
//  Created by AI on 22.04.2025.
//

import Foundation
import SwiftData
import Domain

@Model
class ChallengeCompletionPersistenceModel : Identifiable {

    var id: UUID = UUID()
    var challengeId: UUID = UUID()
    var date: Date = Date()
    var isCompleted: Bool = true
    var updatedAt: Date = Date()

    // Sync fields
    var isSoftDeleted: Bool = false
    var deletedAt: Date?

    init(id: UUID = UUID(), challengeId: UUID = UUID(), date: Date = Date(), isCompleted: Bool = true, updatedAt: Date = Date(), isSoftDeleted: Bool = false, deletedAt: Date? = nil) {
        self.id = id
        self.challengeId = challengeId
        self.date = date
        self.isCompleted = isCompleted
        self.updatedAt = updatedAt
        self.isSoftDeleted = isSoftDeleted
        self.deletedAt = deletedAt
    }
}

extension ChallengeCompletionPersistenceModel {
    var domainModel: ChallengeCompletion {
        .init(id: id, challengeId: challengeId, date: date, isCompleted: isCompleted, updatedAt: updatedAt)
    }

    convenience init (domainModel: ChallengeCompletion) {
        self.init(
            id: domainModel.id,
            challengeId: domainModel.challengeId,
            date: domainModel.date,
            isCompleted: domainModel.isCompleted,
            updatedAt: domainModel.updatedAt,
            isSoftDeleted: false,
            deletedAt: nil
        )
    }
}
