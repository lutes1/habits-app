//
//  WidgetHabit.swift
//  Domain
//
//  Created by Petru Lutenco on 10/12/25.
//

import Foundation

public struct WidgetHabit: Sendable, Identifiable, Comparable {
    
    public init(habit: Habit, completion: HabitCompletion? = nil) {
        self.habit = habit
        self.completion = completion
    }
    
    public let habit: Habit
    public let completion: HabitCompletion?
    
    public var id: UUID { habit.id }
    
    public static func < (lhs: WidgetHabit, rhs: WidgetHabit) -> Bool {
        lhs.habit.order < rhs.habit.order
    }
}
