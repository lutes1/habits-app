//
//  Habit.swift
//  Domain
//
//  Created by AI on 22.04.2025.
//

import Foundation

public struct Habit: Identifiable, Equatable, Sendable {
    public let id: UUID
    public let title: String
    public let description: String?
    public let createdAt: Date
    public let updatedAt: Date
    public let order: Int
    public let activeDays: [Weekday]
    public let isArchived: Bool
    
    public init(
        id: UUID,
        title: String,
        description: String? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        order: Int = 0,
        activeDays: [Weekday] = Weekday.allCases,
        isArchived: Bool = false
    ) {
        self.id = id
        self.title = title
        self.description = description
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.order = order
        self.activeDays = activeDays
        self.isArchived = isArchived
    }
    
    public func clonedWith(
        id: UUID? = nil,
        title: String? = nil,
        description: String?? = nil,
        createdAt: Date? = nil,
        updatedAt: Date? = nil,
        order: Int? = nil,
        activeDays: [Weekday]? = nil,
        isArchived: Bool? = nil
    ) -> Habit {
        .init(
            id: id ?? self.id,
            title: title ?? self.title,
            description: description ?? self.description,
            createdAt: createdAt ?? self.createdAt,
            updatedAt: updatedAt ?? self.updatedAt,
            order: order ?? self.order,
            activeDays: activeDays ?? self.activeDays,
            isArchived: isArchived ?? self.isArchived
        )
    }
}
