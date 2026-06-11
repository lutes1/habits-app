//
//  HabitProgressDefinition.swift
//  Domain
//
//  Created by Petru Lutenco on 4/24/25.
//

import Foundation

public struct HabitProgressDefinition: Equatable, Sendable, Identifiable {
    public let id: UUID
    public let title: String?
    public let goal: Int
    public let step: Int
    
    public init(id: UUID, title: String?, goal: Int, step: Int) {
        self.id = id
        self.title = title
        self.goal = goal
        self.step = step
    }
}
