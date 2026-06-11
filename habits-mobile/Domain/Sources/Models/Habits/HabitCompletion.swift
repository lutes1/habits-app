//
//  HabitCompletion.swift
//  Domain
//
//  Created by Petru Lutenco on 4/23/25.
//

import Foundation

public struct HabitCompletion: Identifiable, Equatable, Hashable, Sendable {
    public let id: UUID
    public let habitId: UUID
    public let date: Date
    public let isCompleted: Bool
    public let updatedAt: Date

    public init(id: UUID, habitId: UUID, date: Date, isCompleted: Bool = true, updatedAt: Date = Date()) {
        self.id = id
        self.habitId = habitId
        self.date = date
        self.isCompleted = isCompleted
        self.updatedAt = updatedAt
    }
    
    public func clonedWith(isCompleted: Bool) -> HabitCompletion {
        HabitCompletion(
            id: self.id,
            habitId: self.habitId,
            date: self.date,
            isCompleted: isCompleted,
            updatedAt: self.updatedAt
        )
    }
}
