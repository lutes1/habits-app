//
//  HabitPersistenceModel.swift
//  Data
//
//  Created by Petru Lutenco on 4/23/25.
//

import Foundation
import SwiftData
import Domain

@Model
class HabitPersistenceModel : Identifiable {

    var id: UUID = UUID()
    var title: String = ""
    var habitDescription: String?
    var createdAt: Date = Date()
    var order: Int = 0
    var activeDaysRaw: Data = Data()

    // Sync fields
    var updatedAt: Date = Date()
    var isSoftDeleted: Bool = false
    var deletedAt: Date? = nil
    var isArchived: Bool = false

    init(
        id: UUID = UUID(),
        title: String = "",
        description: String? = nil,
        createdAt: Date = Date(),
        order: Int = 0,
        activeDaysRaw: Data = Data(),
        updatedAt: Date = Date(),
        isSoftDeleted: Bool = false,
        deletedAt: Date? = nil,
        isArchived: Bool = false
    ) {
        self.id = id
        self.title = title
        self.habitDescription = description
        self.createdAt = createdAt
        self.order = order
        self.activeDaysRaw = activeDaysRaw
        self.updatedAt = updatedAt
        self.isSoftDeleted = isSoftDeleted
        self.deletedAt = deletedAt
        self.isArchived = isArchived
    }
}

extension HabitPersistenceModel {
    var domainModel: Habit {
        // Decode activeDays from raw data
        let activeDays: [Weekday]
        if !activeDaysRaw.isEmpty,
           let decoded = try? JSONDecoder().decode([Weekday].self, from: activeDaysRaw) {
            activeDays = decoded
        } else {
            // Default to all days
            activeDays = Weekday.allCases
        }

        return .init(
            id: id,
            title: title,
            description: habitDescription,
            createdAt: createdAt,
            updatedAt: updatedAt,
            order: order,
            activeDays: activeDays,
            isArchived: isArchived
        )
    }
    
    convenience init (domainModel: Habit) {
        let activeDaysRaw = (try? JSONEncoder().encode(domainModel.activeDays)) ?? Data()

        self.init(
            id: domainModel.id,
            title: domainModel.title,
            description: domainModel.description,
            createdAt: domainModel.createdAt,
            order: domainModel.order,
            activeDaysRaw: activeDaysRaw,
            updatedAt: domainModel.updatedAt,
            isSoftDeleted: false,
            deletedAt: nil,
            isArchived: domainModel.isArchived
        )
    }
}
