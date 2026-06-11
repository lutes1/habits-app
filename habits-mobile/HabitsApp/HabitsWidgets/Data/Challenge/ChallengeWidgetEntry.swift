//
//  ChallengeWidgetEntry.swift
//  HabitWidgetExtension
//

import WidgetKit
import Foundation
import Domain

struct ChallengeWidgetEntry: TimelineEntry {
    let date: Date
    let challengeId: String?
    let challengeTitle: String?
    let challengeState: ChallengeState?
    let isCompletedToday: Bool
    let remainingDays: Int
    let skippedDays: Int
    let monthName: String
    let completedDays: Set<Int>
    let firstEntryDate: Date?

    init(
        date: Date,
        challengeId: String?,
        challengeTitle: String?,
        challengeState: ChallengeState? = nil,
        isCompletedToday: Bool,
        remainingDays: Int,
        skippedDays: Int,
        monthName: String? = nil,
        completedDays: Set<Int> = [],
        firstEntryDate: Date? = nil
    ) {
        self.date = date
        self.challengeId = challengeId
        self.challengeTitle = challengeTitle
        self.challengeState = challengeState
        self.isCompletedToday = isCompletedToday
        self.remainingDays = remainingDays
        self.skippedDays = skippedDays
        self.monthName = monthName ?? Self._monthName(for: date)
        self.completedDays = completedDays
        self.firstEntryDate = firstEntryDate
    }

    private static func _monthName(for date: Date) -> String {
        let monthFormatter = DateFormatter()
        monthFormatter.dateFormat = "MMMM"
        return monthFormatter.string(from: date)
    }
}
