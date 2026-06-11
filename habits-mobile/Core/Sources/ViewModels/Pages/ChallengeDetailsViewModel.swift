//
//  ChallengeDetailsViewModel.swift
//  Core
//
//  Created by AI on 03.12.2025.
//

import Foundation
import Domain
import Shared

@MainActor
public protocol ChallengeDetailsPageActionsProtocol {
    func dismiss()
    func reloadChallenges()
    func presentContinueChallenge(_ challenge: Challenge)
}

@MainActor
public protocol ChallengeDetailsViewModelProtocol: ViewModelProtocol {
    var challenge: Challenge! { get }
    var dateDisplayString: String { get }
    var remainingDays: Int { get }
    var longestStreak: Int { get }
    var historyCalendarDays: [CalendarDay] { get }
    var historyCompletedDays: Set<Date> { get }
    var canEditReward: Bool { get }
    
    func initialize(actions: ChallengeDetailsPageActionsProtocol, challenge: Challenge, referenceDate: Date)
    func updateChallenge(title: String, description: String, reward: String)
    func toggleCompletion(for date: Date)
    func completeAllPastDays()
    func restartChallenge()
    func archiveChallenge()
    func continueChallenge()
}

@MainActor
@Observable
class ChallengeDetailsViewModel: ViewModel, ChallengeDetailsViewModelProtocol {
    private let _challengesUseCase: ChallengesUseCaseProtocol
    private let _challengeDaysUseCase: ChallengeDaysUseCaseProtocol
    private var _actions: ChallengeDetailsPageActionsProtocol!
    private var _referenceDate: Date = Date()
    
    private(set) var challenge: Challenge!
    private var _completions: Set<ChallengeCompletion> = []
    private(set) var historyCalendarDays: [CalendarDay] = []
    private(set) var historyCompletedDays: Set<Date> = []
    
    var dateDisplayString: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        let formattedDate = formatter.string(from: challenge.createdAt)
        return LocalizedConstants.startedDate(formattedDate)
    }
    
    var remainingDays: Int {
        _challengeDaysUseCase.remainingDays(
            challenge: challenge,
            completions: _completions,
            referenceDate: _referenceDate
        )
    }

    var longestStreak: Int {
        let calendar = Calendar.current
        let startDate = calendar.startOfDay(for: challenge.createdAt)
        let endDate = calendar.startOfDay(for: _referenceDate)
        let completedDays = Set(historyCompletedDays.map { calendar.startOfDay(for: $0) })

        var maxStreak = 0
        var currentStreak = 0
        var date = startDate

        while date <= endDate {
            if completedDays.contains(date) {
                currentStreak += 1
                maxStreak = max(maxStreak, currentStreak)
            } else {
                currentStreak = 0
            }

            guard let nextDate = calendar.date(byAdding: .day, value: 1, to: date) else {
                break
            }
            date = nextDate
        }

        return maxStreak
    }
    
    var canEditReward: Bool {
        let calendar = Calendar.current
        let startDate = calendar.startOfDay(for: challenge.createdAt)
        let referenceDay = calendar.startOfDay(for: _referenceDate)
        let elapsedDays = (calendar.dateComponents([.day], from: startDate, to: referenceDay).day ?? 0) + 1
        let editableDays = max(1, challenge.days / 2)
        return elapsedDays <= editableDays
    }
    
    init(
        challengesUseCase: ChallengesUseCaseProtocol,
        challengeDaysUseCase: ChallengeDaysUseCaseProtocol,
        analyticsService: AnalyticsServiceProtocol,
        toastProvider: ToastProviderProtocol,
        logger: AppLoggerProtocol
    ) {
        _challengesUseCase = challengesUseCase
        _challengeDaysUseCase = challengeDaysUseCase
        super.init(analyticsService: analyticsService, toastProvider: toastProvider, logger: logger)
    }
    
    func initialize(actions: ChallengeDetailsPageActionsProtocol, challenge: Challenge, referenceDate: Date) {
        _actions = actions
        self.challenge = challenge
        _referenceDate = referenceDate
        _loadCompletions()
    }
    
    func updateChallenge(title: String, description: String, reward: String) {
        guard !challenge.isArchived else { return }
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedDescription = description.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedReward = reward.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !trimmedTitle.isEmpty else {
            return
        }
        
        let updatedChallenge = challenge.clonedWith(
            title: trimmedTitle,
            description: trimmedDescription.isEmpty ? nil : trimmedDescription,
            reward: trimmedReward.isEmpty ? nil : trimmedReward
        )
        
        _saveChallenge(updatedChallenge)
    }

    func toggleCompletion(for date: Date) {
        guard !challenge.isArchived else { return }
        let calendar = Calendar.current
        let todayStart = calendar.startOfDay(for: Date())
        let selectedDate = calendar.startOfDay(for: date)

        guard let window = _challengeWindow() else {
            return
        }

        guard selectedDate >= window.startDate,
              selectedDate <= window.endDate,
              selectedDate <= todayStart
        else {
            return
        }

        if let latestCompleted = _latestCompletedDate(
            startDate: window.startDate,
            endDate: min(window.endDate, todayStart)
        ), selectedDate < latestCompleted {
            return
        }

        let existingCompletion = _completion(for: selectedDate)

        if calendar.isDate(selectedDate, inSameDayAs: todayStart) == false {
            if existingCompletion?.isCompleted == true {
                return
            }
        }

        hapticFeedback(.light)

        Task {
            do {
                let completion = try await _challengesUseCase.toggleCompletion(
                    challengeId: challenge.id,
                    date: selectedDate
                )
                _replaceCompletion(completion)
                _refreshHistory()
                await _refreshChallengeState()
                _actions.reloadChallenges()
            } catch {
                onError(error, message: "Unable to update challenge completion", showToast: true)
            }
        }
    }

    func completeAllPastDays() {
        guard !challenge.isArchived else { return }
        let calendar = Calendar.current
        let todayStart = calendar.startOfDay(for: Date())
        guard let window = _challengeWindow() else {
            return
        }

        guard let yesterday = calendar.date(byAdding: .day, value: -1, to: todayStart) else {
            return
        }
        let endDate = min(yesterday, window.endDate)
        guard endDate >= window.startDate else {
            return
        }

        Task {
            do {
                var currentDate = window.startDate
                while currentDate <= endDate {
                    let existingCompletion = _completion(for: currentDate)
                    if existingCompletion?.isCompleted != true {
                        let completion = try await _challengesUseCase.toggleCompletion(
                            challengeId: challenge.id,
                            date: currentDate
                        )
                        _replaceCompletion(completion)
                    }
                    guard let nextDate = calendar.date(byAdding: .day, value: 1, to: currentDate) else {
                        break
                    }
                    currentDate = nextDate
                }

                _refreshHistory()
                await _refreshChallengeState()
                _actions.reloadChallenges()
            } catch {
                onError(error, message: "Unable to update challenge completion", showToast: true)
            }
        }
    }

    func restartChallenge() {
        guard !challenge.isArchived else { return }
        Task {
            do {
                let record = ChallengeStartRecord(
                    id: UUID(),
                    challengeId: challenge.id,
                    date: Date(),
                    type: .restarted,
                    updatedAt: Date()
                )
                try await _challengesUseCase.addStartRecord(record)
                await _refreshChallengeState()
                _refreshHistory()
                _actions.reloadChallenges()
            } catch {
                onError(error, message: "Unable to restart challenge", showToast: true)
            }
        }
    }

    func archiveChallenge() {
        guard !challenge.isArchived else { return }
        Task {
            do {
                try await _challengesUseCase.archive(challengeWithId: challenge.id)
                self.challenge = challenge.clonedWith(
                    updatedAt: Date(),
                    isArchived: true
                )
                _actions.reloadChallenges()
            } catch {
                onError(error, message: "Unable to archive challenge", showToast: true)
            }
        }
    }

    func continueChallenge() {
        guard !challenge.isArchived else { return }
        _actions.presentContinueChallenge(challenge)
    }
    
    private func _saveChallenge(_ updatedChallenge: Challenge) {
        Task {
            do {
                try await _challengesUseCase.updateOrInsert(challenge: updatedChallenge)
                self.challenge = updatedChallenge
                _actions.reloadChallenges()
            } catch {
                onError(error, message: "Unable to update challenge", showToast: true)
            }
        }
    }

    private func _loadCompletions() {
        Task {
            do {
                let completions = try await _challengesUseCase.getAllCompletions(
                    forChallengeId: challenge.id
                )
                _completions = completions
                _refreshHistory()
                await _refreshChallengeState()
            } catch {
                onError(error, message: "Unable to load challenge progress", showToast: false)
            }
        }
    }

    private func _refreshChallengeState() async {
        do {
            let challenges = try await _challengesUseCase.getChallenges()
            if let refreshedChallenge = challenges.first(where: { $0.id == challenge.id }) {
                self.challenge = refreshedChallenge
            }
        } catch {
            onError(error, message: "Unable to refresh challenge", showToast: false)
        }
    }

    private func _completion(for date: Date) -> ChallengeCompletion? {
        let calendar = Calendar.current
        return _completions.first {
            $0.challengeId == challenge.id && calendar.isDate($0.date, inSameDayAs: date)
        }
    }

    private func _replaceCompletion(_ completion: ChallengeCompletion) {
        let calendar = Calendar.current
        let filtered = _completions.filter {
            $0.challengeId != completion.challengeId || !calendar.isDate($0.date, inSameDayAs: completion.date)
        }
        _completions = Set(filtered)
        _completions.insert(completion)
    }

    private func _challengeWindow() -> (startDate: Date, endDate: Date)? {
        guard challenge.days > 0 else {
            return nil
        }

        let calendar = Calendar.current
        let startDate = calendar.startOfDay(for: challenge.createdAt)
        guard let endDate = calendar.date(byAdding: .day, value: challenge.days - 1, to: startDate) else {
            return nil
        }

        return (startDate, endDate)
    }

    private func _latestCompletedDate(startDate: Date, endDate: Date) -> Date? {
        let calendar = Calendar.current
        return _completions
            .filter { $0.isCompleted }
            .map { calendar.startOfDay(for: $0.date) }
            .filter { $0 >= startDate && $0 <= endDate }
            .max()
    }

    private func _refreshHistory() {
        let calendar = Calendar.current
        guard let monthInterval = calendar.dateInterval(of: .month, for: _referenceDate) else {
            historyCalendarDays = []
            historyCompletedDays = []
            return
        }

        let startOfMonth = calendar.startOfDay(for: monthInterval.start)
        let endOfMonth = calendar.startOfDay(
            for: calendar.date(byAdding: .day, value: -1, to: monthInterval.end) ?? _referenceDate
        )
        let startDate = calendar.dateInterval(of: .weekOfYear, for: startOfMonth)?.start ?? startOfMonth
        let endWeekStart = calendar.dateInterval(of: .weekOfYear, for: endOfMonth)?.start ?? endOfMonth
        let endDate = calendar.date(byAdding: .day, value: 6, to: endWeekStart) ?? endOfMonth

        let allDays = _generateDays(from: startDate, to: endDate, referenceDate: _referenceDate)

        let createdAtStart = calendar.startOfDay(for: challenge.createdAt)
        let completedDates = _completions
            .filter { $0.isCompleted }
            .map { calendar.startOfDay(for: $0.date) }
            .filter { $0 >= createdAtStart && $0 >= startDate && $0 <= endDate }

        historyCalendarDays = allDays
        historyCompletedDays = Set(completedDates)
    }

    private func _generateDays(from startDate: Date, to endDate: Date, referenceDate: Date) -> [CalendarDay] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: referenceDate)
        var days: [CalendarDay] = []
        var currentDate = calendar.startOfDay(for: startDate)
        let endDay = calendar.startOfDay(for: endDate)

        while currentDate <= endDay {
            let dayNumber = calendar.component(.day, from: currentDate)
            let state: CalendarDayCorrelation = currentDate > today ? .future : .current
            days.append(CalendarDay(day: dayNumber, state: state, date: currentDate))
            currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate) ?? currentDate
        }

        return days
    }
}
