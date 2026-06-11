//
//  HabitApiModel.swift
//  Data
//
//  Created by Claude Code on 19.11.2025.
//

import Foundation
import Domain

/// API model for Habit entity - used for server sync
struct HabitApiModel: Codable {
    let id: String
    let createdAt: String
    let updatedAt: String
    let isDeleted: Bool
    let deletedAt: String?
    let isArchived: Bool?

    let title: String
    let description: String?
    let order: Int
    let activeDays: [String]
}

extension HabitApiModel {
    /// Convert from persistence model to API model
    init(from persistence: HabitPersistenceModel) {
        self.id = persistence.id.uuidString
        self.createdAt = persistence.createdAt.iso8601WithMilliseconds
        self.updatedAt = persistence.updatedAt.iso8601WithMilliseconds
        self.isDeleted = persistence.isSoftDeleted
        self.deletedAt = persistence.deletedAt?.iso8601WithMilliseconds
        self.isArchived = persistence.isArchived

        self.title = persistence.title
        self.description = persistence.habitDescription
        self.order = persistence.order

        // Decode activeDays from raw data
        if !persistence.activeDaysRaw.isEmpty,
           let decoded = try? JSONDecoder().decode([Weekday].self, from: persistence.activeDaysRaw) {
            self.activeDays = decoded.map { $0.rawValue }
        } else {
            self.activeDays = Weekday.allCases.map { $0.rawValue }
        }
    }

    /// Convert from API model to persistence model
    func toPersistenceModel() -> HabitPersistenceModel {
        // Convert activeDays back to [Weekday]
        let weekdayArray = activeDays.compactMap { Weekday(rawValue: $0) }
        let activeDaysRaw = (try? JSONEncoder().encode(weekdayArray)) ?? Data()

        return HabitPersistenceModel(
            id: UUID(uuidString: id) ?? UUID(),
            title: title,
            description: description,
            createdAt: Date(iso8601WithMilliseconds: createdAt) ?? Date(),
            order: order,
            activeDaysRaw: activeDaysRaw,
            updatedAt: Date(iso8601WithMilliseconds: updatedAt) ?? Date(),
            isSoftDeleted: isDeleted,
            deletedAt: deletedAt != nil ? Date(iso8601WithMilliseconds: deletedAt!) : nil,
            isArchived: isArchived ?? false
        )
    }
}
