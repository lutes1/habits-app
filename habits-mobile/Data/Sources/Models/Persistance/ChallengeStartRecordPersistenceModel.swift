//
//  ChallengeStartRecordPersistenceModel.swift
//  Data
//
//  Created by AI on 08.02.2026.
//

import Foundation
import SwiftData
import Domain

@Model
class ChallengeStartRecordPersistenceModel: Identifiable {
    var id: UUID = UUID()
    var challengeId: UUID = UUID()
    var date: Date = Date()
    var typeRaw: String = ChallengeStartRecordType.restarted.rawValue
    var updatedAt: Date = Date()
    
    // Sync fields
    var isSoftDeleted: Bool = false
    var deletedAt: Date? = nil
    
    init(
        id: UUID = UUID(),
        challengeId: UUID = UUID(),
        date: Date = Date(),
        typeRaw: String = ChallengeStartRecordType.restarted.rawValue,
        updatedAt: Date = Date(),
        isSoftDeleted: Bool = false,
        deletedAt: Date? = nil
    ) {
        self.id = id
        self.challengeId = challengeId
        self.date = date
        self.typeRaw = typeRaw
        self.updatedAt = updatedAt
        self.isSoftDeleted = isSoftDeleted
        self.deletedAt = deletedAt
    }
}

extension ChallengeStartRecordPersistenceModel {
    var domainModel: ChallengeStartRecord {
        let type = ChallengeStartRecordType(rawValue: typeRaw) ?? .restarted
        return .init(
            id: id,
            challengeId: challengeId,
            date: date,
            type: type,
            updatedAt: updatedAt
        )
    }
    
    convenience init(domainModel: ChallengeStartRecord) {
        self.init(
            id: domainModel.id,
            challengeId: domainModel.challengeId,
            date: domainModel.date,
            typeRaw: domainModel.type.rawValue,
            updatedAt: domainModel.updatedAt,
            isSoftDeleted: false,
            deletedAt: nil
        )
    }
}
