//
//  InProgressHabitProgressDefinition.swift
//  Core
//
//  Created by Petru Lutenco on 4/24/25.
//

import Foundation
import Domain

public struct NewHabitProgressDefinition: Identifiable, Equatable {
    public let id: UUID = UUID()
    public var title: String = ""
    public var goal: Int = 10
    public var step: Int = 1
    
    public init() { }
}

extension NewHabitProgressDefinition {
    var definition: HabitProgressDefinition {
        .init(id: id, title: title.isEmpty ? nil : title, goal: goal, step: step)
    }
}
