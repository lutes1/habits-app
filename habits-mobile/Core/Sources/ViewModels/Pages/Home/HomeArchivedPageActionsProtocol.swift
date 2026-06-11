//
//  HomeArchivedPageActionsProtocol.swift
//  Core
//
//  Created by Codex on 03.12.2025.
//

import Foundation
import Domain

@MainActor
public protocol HomeArchivedPageActionsProtocol: HomeSubpageActionsProtocol {
    func showHabitDetails(_ habit: Habit, forDate date: Date)
    func showChallengeDetails(_ challenge: Challenge, referenceDate: Date)
}
