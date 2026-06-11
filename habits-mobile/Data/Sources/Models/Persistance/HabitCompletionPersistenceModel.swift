//
//  HabitCompletionPersistenceModel.swift
//  Data
//
//  Created by Petru Lutenco on 4/23/25.
//

import Foundation
import SwiftData
import Domain

@Model
class HabitCompletionPersistenceModel : Identifiable {

    var id: UUID = UUID()
    var habitId: UUID = UUID()
    var date: Date = Date()
    var isCompleted: Bool = true
    var updatedAt: Date = Date()

    // Sync fields
    var isSoftDeleted: Bool = false
    var deletedAt: Date?

    init(id: UUID = UUID(), habitId: UUID = UUID(), date: Date = Date(), isCompleted: Bool = true, updatedAt: Date = Date(), isSoftDeleted: Bool = false, deletedAt: Date? = nil) {
        self.id = id
        self.habitId = habitId
        self.date = date
        self.isCompleted = isCompleted
        self.updatedAt = updatedAt
        self.isSoftDeleted = isSoftDeleted
        self.deletedAt = deletedAt
    }
}

extension HabitCompletionPersistenceModel {
    var domainModel: HabitCompletion {
        .init(id: id, habitId: habitId, date: date, isCompleted: isCompleted, updatedAt: updatedAt)
    }

    convenience init (domainModel: HabitCompletion) {
        self.init(
            id: domainModel.id,
            habitId: domainModel.habitId,
            date: domainModel.date,
            isCompleted: domainModel.isCompleted,
            updatedAt: domainModel.updatedAt,
            isSoftDeleted: false,
            deletedAt: nil
        )
    }
}
