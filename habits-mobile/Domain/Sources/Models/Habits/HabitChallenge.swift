//
//  HabitChallenge.swift
//  Domain
//
//  Created by Petru Lutenco on 4/24/25.
//

import Foundation

public struct HabitChallenge: Equatable, Sendable, Identifiable {
    public let id: UUID
    public let daysCount: Int
    public let startDate: Date
    
    public init(id: UUID, daysCount: Int, startDate: Date = Date()) {
        self.id = id
        self.daysCount = daysCount
        self.startDate = startDate
    }
} 