//
//  NewChallengeViewModel.swift
//  Core
//
//  Created by AI on 01.12.2025.
//

import Foundation
import Domain
import Shared

@MainActor
public protocol NewChallengePageActionsProtocol {
    func onChallengeSaved(_ challenge: Challenge)
    func onCancelled()
}

@MainActor
public protocol NewChallengeViewModelProtocol: ViewModelProtocol {
    var title: String { get set }
    var description: String { get set }
    var reward: String { get set }
    var headerTitle: String { get }
    var actionTitle: String { get }
    var isValid: Bool { get }
    var hasNotes: Bool { get set }
    var challengeDurationUnit: ChallengeDurationUnit { get set }
    var durationValueText: String { get set }
    var showDaysRangeError: Bool { get }
    var daysRangeErrorMessage: String { get }
    
    func initialize(actions: NewChallengePageActionsProtocol)
    func cancel()
    func save()
    func configureForContinuation(from challenge: Challenge)
    func updateDurationValueText(_ newValue: String)
    func updateDaysFocus(wasFocused: Bool, isFocused: Bool)
}

@MainActor
@Observable
class NewChallengeViewModel: ViewModel, NewChallengeViewModelProtocol {
    private var _actions: NewChallengePageActionsProtocol!
    private var _originChallengeId: UUID?
    private var _isContinuation: Bool = false
    
    var title: String = ""
    var description: String = ""
    var reward: String = ""
    var hasNotes: Bool = false
    var challengeDurationUnit: ChallengeDurationUnit = .days {
        didSet {
            if showDaysRangeError {
                showDaysRangeError = false
            }
        }
    }
    
    var durationValueText: String = "7"
    var showDaysRangeError: Bool = false

    var headerTitle: String {
        _isContinuation ? LocalizedConstants.continueChallengeTitle : LocalizedConstants.newChallenge
    }

    var actionTitle: String {
        _isContinuation ? LocalizedConstants.continueAction : LocalizedConstants.save
    }
    
    var daysRangeErrorMessage: String {
        let minimum = challengeDurationUnit == .days ? Self.minimumDays : Self.minimumMonths
        if challengeDurationUnit == .days {
            return String(format: LocalizedConstants.minimumDays, minimum)
        } else {
            return minimum == 1
                ? LocalizedConstants.minimumMonth
                : String(format: LocalizedConstants.minimumMonths, minimum)
        }
    }
    
    var isValid: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && _resolvedDays() != nil
    }
    
    func initialize(actions: NewChallengePageActionsProtocol) {
        _actions = actions
    }
    
    func cancel() {
        _actions.onCancelled()
    }
    
    func save() {
        guard isValid, let durationInDays = _resolvedDays() else {
            return
        }
        
        let challenge = Challenge(
            id: UUID(),
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            description: hasNotes ? description.trimmingCharacters(in: .whitespacesAndNewlines) : nil,
            reward: reward.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : reward.trimmingCharacters(in: .whitespacesAndNewlines),
            createdAt: Date(),
            order: 0,
            days: durationInDays,
            originChallengeId: _originChallengeId
        )
        
        _actions.onChallengeSaved(challenge)
    }

    func configureForContinuation(from challenge: Challenge) {
        _isContinuation = true
        _originChallengeId = challenge.id
        title = challenge.title
        description = challenge.description ?? ""
        hasNotes = !(challenge.description?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true)
        reward = challenge.reward ?? ""
        challengeDurationUnit = .days
        durationValueText = "\(challenge.days)"
        showDaysRangeError = false
    }

    func updateDurationValueText(_ newValue: String) {
        if showDaysRangeError {
            showDaysRangeError = false
        }
        let filtered = newValue
            .drop {
                $0 == "0"
            }
            .filter {
                $0.isNumber
            }
            .prefix(5)

        let filteredString = String(filtered)
        if durationValueText != filteredString {
            durationValueText = filteredString
        }
    }
    
    func updateDaysFocus(wasFocused: Bool, isFocused: Bool) {
        guard wasFocused, !isFocused else {
            return
        }
        
        if !_daysAreWithinRange() {
            showDaysRangeError = true
        }
    }
    
    private func _daysAreWithinRange() -> Bool {
        guard let durationValue = Int(durationValueText) else {
            return false
        }
        
        let minimum = challengeDurationUnit == .days ? Self.minimumDays : Self.minimumMonths
        return durationValue >= minimum
    }
    
    private func _resolvedDays() -> Int? {
        guard let durationValue = Int(durationValueText) else {
            return nil
        }
        
        guard _daysAreWithinRange() else {
            return nil
        }
        
        switch challengeDurationUnit {
            case .days:
                return durationValue
            case .months:
                return _daysFromMonths(durationValue)
        }
    }

    private func _daysFromMonths(_ durationValue: Int) -> Int {
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: Date())
        guard let end = calendar.date(byAdding: .month, value: durationValue, to: start) else {
            return durationValue
        }
        let dayCount = calendar.dateComponents([.day], from: start, to: end).day ?? 0
        return dayCount + 1
    }

    private static let minimumDays: Int = 3
    private static let minimumMonths: Int = 1
}
