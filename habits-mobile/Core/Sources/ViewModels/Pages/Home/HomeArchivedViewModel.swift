//
//  HomeArchivedViewModel.swift
//  Core
//
//  Created by Codex on 03.12.2025.
//

import Foundation
import Domain
import Shared

@MainActor
public protocol HomeArchivedViewModelProtocol: ViewModelProtocol {
    var archivedHabits: [Habit] { get }
    var archivedChallenges: [Challenge] { get }
    func initialize(actions: HomeArchivedPageActionsProtocol)
    func refresh() async
    func deleteHabit(_ habitId: UUID)
    func deleteChallenge(_ challengeId: UUID)
    func openHabit(_ habit: Habit)
    func openChallenge(_ challenge: Challenge)
    func dismiss()
}

@MainActor
@Observable
final class HomeArchivedViewModel: ViewModel, HomeArchivedViewModelProtocol {
    private let _habitsUseCases: HabitsUseCasesProtocol
    private let _challengesUseCase: ChallengesUseCaseProtocol
    private var _actions: HomeArchivedPageActionsProtocol?
    
    var archivedHabits: [Habit] = []
    var archivedChallenges: [Challenge] = []
    
    init(
        habitsUseCases: HabitsUseCasesProtocol,
        challengesUseCase: ChallengesUseCaseProtocol,
        analyticsService: AnalyticsServiceProtocol,
        toastProvider: ToastProviderProtocol,
        logger: AppLoggerProtocol
    ) {
        _habitsUseCases = habitsUseCases
        _challengesUseCase = challengesUseCase
        super.init(analyticsService: analyticsService, toastProvider: toastProvider, logger: logger)
    }
    
    func initialize(actions: HomeArchivedPageActionsProtocol) {
        _actions = actions
        Task { await refresh() }
    }
    
    func refresh() async {
        pageState = .loading
        do {
            async let habitsTask = try await _habitsUseCases.getArchivedHabits()
            async let challengesTask = try await _challengesUseCase.getArchivedChallenges()
            let (habits, challenges) = try await (habitsTask, challengesTask)
            archivedHabits = habits.sorted { $0.updatedAt > $1.updatedAt }
            archivedChallenges = challenges.sorted { $0.updatedAt > $1.updatedAt }
            pageState = .ready
        } catch {
            onError(error, message: "Unable to load archived items", updatePageState: true, showToast: true)
        }
    }
    
    func deleteHabit(_ habitId: UUID) {
        guard let deletedHabit = archivedHabits.first(where: { $0.id == habitId }) else { return }
        archivedHabits.removeAll { $0.id == habitId }
        Task {
            do {
                try await _habitsUseCases.remove(habitWithId: habitId)
            } catch {
                archivedHabits.append(deletedHabit)
                onError(error, message: "Unable to delete the habit, please try again later")
            }
        }
    }
    
    func deleteChallenge(_ challengeId: UUID) {
        guard let deletedChallenge = archivedChallenges.first(where: { $0.id == challengeId }) else { return }
        archivedChallenges.removeAll { $0.id == challengeId }
        Task {
            do {
                try await _challengesUseCase.remove(challengeWithId: challengeId)
            } catch {
                archivedChallenges.append(deletedChallenge)
                onError(error, message: "Unable to delete the challenge, please try again later")
            }
        }
    }
    
    func openHabit(_ habit: Habit) {
        _actions?.showHabitDetails(habit, forDate: habit.updatedAt)
    }
    
    func openChallenge(_ challenge: Challenge) {
        _actions?.showChallengeDetails(challenge, referenceDate: challenge.updatedAt)
    }
    
    func dismiss() {
        _actions?.dismissHomeSubpage()
    }
}
