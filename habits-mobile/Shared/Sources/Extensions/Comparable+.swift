//
//  Comparable+.swift
//  Shared
//
//  Created by Petru Lutenco on 4/25/25.
//

import Foundation

public extension Comparable {
    func clamped(to limits: ClosedRange<Self>) -> Self {
        return min(max(self, limits.lowerBound), limits.upperBound)
    }
}
