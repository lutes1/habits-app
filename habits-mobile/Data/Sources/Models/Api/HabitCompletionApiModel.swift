//
//  HabitCompletionApiModel.swift
//  Data
//
//  Created by Claude Code on 19.11.2025.
//

import Foundation

/// API model for HabitCompletion entity - used for server sync
struct HabitCompletionApiModel: Codable {
    let id: String
    let createdAt: String
    let updatedAt: String
    let isDeleted: Bool
    let deletedAt: String?

    let habitId: String
    let date: String // YYYY-MM-DD format
    let isCompleted: Bool
}

extension HabitCompletionApiModel {
    /// Convert from persistence model to API model
    init(from persistence: HabitCompletionPersistenceModel) {
        self.id = persistence.id.uuidString
        // Use updatedAt for createdAt since we don't store createdAt for completions
        self.createdAt = persistence.updatedAt.iso8601WithMilliseconds
        self.updatedAt = persistence.updatedAt.iso8601WithMilliseconds
        self.isDeleted = persistence.isSoftDeleted
        self.deletedAt = persistence.deletedAt?.iso8601WithMilliseconds

        self.habitId = persistence.habitId.uuidString
        self.date = persistence.date.yyyyMMdd
        self.isCompleted = persistence.isCompleted
    }

    /// Convert from API model to persistence model
    func toPersistenceModel() -> HabitCompletionPersistenceModel {
        return HabitCompletionPersistenceModel(
            id: UUID(uuidString: id) ?? UUID(),
            habitId: UUID(uuidString: habitId) ?? UUID(),
            date: Date(yyyyMMdd: date) ?? Date(),
            isCompleted: isCompleted,
            updatedAt: Date(iso8601WithMilliseconds: updatedAt) ?? Date(),
            isSoftDeleted: isDeleted,
            deletedAt: deletedAt != nil ? Date(iso8601WithMilliseconds: deletedAt!) : nil
        )
    }
}
