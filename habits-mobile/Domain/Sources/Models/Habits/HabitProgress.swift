//
//  HabitProgress.swift
//  Domain
//
//  Created by Petru Lutenco on 4/24/25.
//

import Foundation

public struct HabitProgress: Identifiable, Hashable, Sendable {
    public let id: UUID
    public let habitId: UUID
    public let definitionId: UUID
    public let amount: Int
    public let date: Date
    public let automaticallyAddedByCompletion: Bool
    
    public init(id: UUID, habitId: UUID, definitionId: UUID, amount: Int, date: Date, automaticallyAddedByCompletion: Bool = false) {
        self.id = id
        self.habitId = habitId
        self.definitionId = definitionId
        self.amount = amount
        self.date = date
        self.automaticallyAddedByCompletion = automaticallyAddedByCompletion
    }
}
