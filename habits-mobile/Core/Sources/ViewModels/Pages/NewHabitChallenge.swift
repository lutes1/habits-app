//
//  NewHabitChallenge.swift
//  Core
//
//  Created by Petru Lutenco on 4/24/25.
//

import Foundation
import Domain

@Observable
public class NewHabitChallenge: Equatable {
    public var daysCount: Int = 30
    
    public var challenge: HabitChallenge {
        HabitChallenge(id: UUID(), daysCount: daysCount, startDate: Date())
    }
    
    public init(daysCount: Int = 30) {
        self.daysCount = daysCount
    }
    
    public static func == (lhs: NewHabitChallenge, rhs: NewHabitChallenge) -> Bool {
        lhs.daysCount == rhs.daysCount
    }
}
