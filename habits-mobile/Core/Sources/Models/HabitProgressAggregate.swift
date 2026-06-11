//
//  HabitProgressAggregate.swift
//  Core
//
//  Created by Petru Lutenco on 4/25/25.
//

import Foundation

public struct HabitProgressAggregate {
    public let total: Int
    public let current: Int
    
    public init(total: Int, current: Int) {
        self.total = total
        self.current = current
    }
    
    public var percentage: Int {
        guard total > 0 else {
            return 0
        }
        
        return Int((Double(current) / Double(total)) * 100)
    }
}
