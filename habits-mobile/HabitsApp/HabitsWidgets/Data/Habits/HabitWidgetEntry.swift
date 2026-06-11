//
//  HabitWidgetEntry.swift
//  HabitWidgetExtension
//

import WidgetKit
import Foundation
import Domain

struct HabitWidgetEntry: TimelineEntry {
    let date: Date
    let habits: [WidgetHabit]
}
