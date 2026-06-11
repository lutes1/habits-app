//
//  ChallengesViewModel.swift
//  Core
//
//  Created by AI on 22.04.2025.
//

import Foundation
import Domain
import Shared
import WidgetKit
import Combine

@MainActor
public protocol ChallengesPageActionsProtocol {
    func showChallengeDetails(_ challenge: Challenge, referenceDate: Date)
    func showHome()
}

@MainActor
public protocol ChallengesViewModelProtocol: CommitmentsViewModelProtocol {
    var challenges: [Challenge] { get }
    
    func initialize(actions: ChallengesPageActionsProtocol, commitmentsActions: CommitmentsPageActionsProtocol)

    func onNewChallengeCreated(_ challenge: Challenge)
    func onChallengeArchived(_ challengeId: UUID)
    func deleteChallenge(_ challengeId: UUID)
    func toggleChallengeCompletion(for challenge: Challenge)
    func isChallengeCompleted(_ challengeId: UUID) -> Bool
    func getRemainingDays(for challenge: Challenge) -> Int
    func cardState(for challenge: Challenge) -> ChallengeCardState
    func reorderChallenges(from source: IndexSet, to destination: Int)
    func showChallengeDetails(_ challenge: Challenge)
    func showHome()
}

public enum ChallengeCardBadgePlacement: Sendable, Equatable {
    case header
    case footer
}

public struct ChallengeCardState: Sendable, Equatable {
    public let badgeText: String?
    public let showsCheckbox: Bool
    public let showsRemainingDays: Bool

    public init(
        badgeText: String?,
        showsCheckbox: Bool,
        showsRemainingDays: Bool
    ) {
        self.badgeText = badgeText
        self.showsCheckbox = showsCheckbox
        self.showsRemainingDays = showsRemainingDays
    }
}

@MainActor
@Observable
class ChallengesViewModel: CommitmentsViewModel, ChallengesViewModelProtocol {
    private var _actions: ChallengesPageActionsProtocol!
    private var _completions: Set<ChallengeCompletion> = []
    private var _allCompletionsByChallenge: [UUID: Set<ChallengeCompletion>] = [:]
    private let _challengesUseCase: ChallengesUseCaseProtocol
    private let _challengeDaysUseCase: ChallengeDaysUseCaseProtocol
    
    public var challenges: [Challenge] = []
    
    init(
        challengesUseCase: ChallengesUseCaseProtocol,
        challengeDaysUseCase: ChallengeDaysUseCaseProtocol,
        displayModeUseCase: DisplayModeUseCaseProtocol,
        appConfiguration: AppConfigurationProtocol,
        serverSyncUseCase: ServerSyncUseCaseProtocol,
        analyticsService: AnalyticsServiceProtocol,
        toastProvider: ToastProviderProtocol,
        logger: AppLoggerProtocol
    ) {
        _challengesUseCase = challengesUseCase
        _challengeDaysUseCase = challengeDaysUseCase
        
        super.init(
            displayModeUseCase: displayModeUseCase,
            appConfiguration: appConfiguration,
            serverSyncUseCase: serverSyncUseCase,
            analyticsService: analyticsService,
            toastProvider: toastProvider,
            logger: logger
        )
    }
    
    public func initialize(actions: ChallengesPageActionsProtocol, commitmentsActions: CommitmentsPageActionsProtocol) {
        _actions = actions
        initializeCommitmentsActions(commitmentsActions)
        setupDisplayMode()
    }
    
    public func reload() {
        setupDisplayMode()
    }
    
    public override func loadDataForCurrentMode() {
        targetDate = getTargetDate()
        pageState = .loading
        
        Task {
            await loadLocalData()
            pageState = .ready
        }
    }
    
    override func loadLocalData() async {
        do {
            async let allChallengesTask = try await _challengesUseCase.getChallenges()
            async let completionsTask = try await _challengesUseCase.getCompletions(for: targetDate)
            
            let allChallenges = try await allChallengesTask
            let completions = try await completionsTask
            
            self.challenges = allChallenges.sorted { $0.order < $1.order }
            self._completions = completions
            self._allCompletionsByChallenge = try await _loadAllCompletions(for: allChallenges)
            
            logger.info("ChallengesViewModel: Data loaded successfully for date \(self.targetDate)")
        } catch {
            logger.error("ChallengesViewModel: Failed to load data - \(error.localizedDescription)")
            if pageState == .loading {
                onError(error, message: "Unable to load challenges, please try again later", showToast: true)
            }
        }
    }
    
    override func onServerDataChanged() async {
        await super.onServerDataChanged()
        logger.info("ChallengesViewModel: Server data changed, reloading widgets")
        reloadWidgets()
    }
    
    func onNewChallengeCreated(_ challenge: Challenge) {
        let maxOrder = challenges.map { $0.order }.max() ?? -1
        let challengeWithOrder = challenge.clonedWith(order: maxOrder + 1)
        
        challenges.append(challengeWithOrder)
        
        Task {
            do {
                try await _challengesUseCase.updateOrInsert(challenge: challengeWithOrder)
                await _syncChanges()
            } catch {
                onError(error, message: "Unable to store the challenge, please try again later")
                reload()
            }
        }
    }

    func onChallengeArchived(_ challengeId: UUID) {
        guard let archivedChallenge = challenges.first(where: { $0.id == challengeId }) else { return }

        challenges.removeAll { $0.id == challengeId }

        Task {
            do {
                try await _challengesUseCase.archive(challengeWithId: challengeId)
                reloadWidgets()
            } catch {
                challenges.append(archivedChallenge)
                onError(error, message: "Unable to archive the challenge, please try again later")
            }
        }
    }
    
    func deleteChallenge(_ challengeId: UUID) {
        guard let deletedChallenge = challenges.first(where: { $0.id == challengeId }) else { return }
        
        challenges.removeAll { $0.id == challengeId }
        
        Task {
            do {
                try await _challengesUseCase.remove(challengeWithId: challengeId)
                reloadWidgets()
            } catch {
                challenges.append(deletedChallenge)
                onError(error, message: "Unable to delete the challenge, please try again later")
            }
        }
    }
    
    func toggleChallengeCompletion(for challenge: Challenge) {
        let today = targetDate
        
        // Find existing completion for this challenge and date
        let existingCompletion = _completions.first {
            $0.challengeId == challenge.id && Calendar.current.isDate($0.date, inSameDayAs: today)
        }
        
        let optimisticCompletion: ChallengeCompletion
        
        if let existing = existingCompletion {
            // Toggle existing completion
            optimisticCompletion = existing.clonedWith(isCompleted: !existing.isCompleted)
            
            // Optimistically update UI
            _completions.remove(existing)
            _completions.insert(optimisticCompletion)
            _updateAllCompletions(for: challenge.id, removing: existing, adding: optimisticCompletion)
        } else {
            // Create new completion if none exists
            optimisticCompletion = ChallengeCompletion(
                id: UUID(),
                challengeId: challenge.id,
                date: today,
                isCompleted: true,
                updatedAt: Date()
            )
            
            // Optimistically update UI
            _completions.insert(optimisticCompletion)
            _updateAllCompletions(for: challenge.id, removing: nil, adding: optimisticCompletion)
        }
        
        hapticFeedback(.light)
        
        Task {
            do {
                let updatedCompletion = try await _challengesUseCase.toggleCompletion(challengeId: challenge.id, date: today)
                
                // Replace optimistic completion with real one
                _completions = _completions.filter { $0.id != optimisticCompletion.id }
                _completions.insert(updatedCompletion)
                _updateAllCompletions(for: challenge.id, removing: optimisticCompletion, adding: updatedCompletion)

                await _refreshChallenges()
                await _syncChanges()
            } catch {
                // Rollback
                _completions.remove(optimisticCompletion)
                if let existing = existingCompletion {
                    _completions.insert(existing)
                }
                _updateAllCompletions(for: challenge.id, removing: optimisticCompletion, adding: existingCompletion)
                
                onError(error, message: "Unable to update the challenge completion, please try again later", showToast: true)
            }
        }
    }
    
    func isChallengeCompleted(_ challengeId: UUID) -> Bool {
        let today = targetDate
        return _completions.contains { completion in
            completion.challengeId == challengeId &&
            Calendar.current.isDate(completion.date, inSameDayAs: today) &&
            completion.isCompleted
        }
    }
    
    func getRemainingDays(for challenge: Challenge) -> Int {
        let completions = _allCompletionsByChallenge[challenge.id] ?? []
        return _challengeDaysUseCase.remainingDays(
            challenge: challenge,
            completions: completions,
            referenceDate: targetDate
        )
    }

    func cardState(for challenge: Challenge) -> ChallengeCardState {
        let badgeText: String?

        switch challenge.state {
        case .pendingFailure:
            let completions = _allCompletionsByChallenge[challenge.id] ?? []
            let skippedDays = max(1, _challengeDaysUseCase.skippedDays(
                challenge: challenge,
                completions: completions,
                referenceDate: targetDate
            ))
            badgeText = LocalizedConstants.skippedDaysCount(skippedDays)
        case .failed:
            badgeText = "Failed"
        case .completed:
            badgeText = "Completed"
        case .pendingCompletion:
            badgeText = nil
        case .created:
            badgeText = nil
        }

        let showsCheckbox = challenge.state == .created || challenge.state == .pendingFailure || challenge.state == .pendingCompletion
        let showsRemainingDays = challenge.state != .completed && challenge.state != .failed

        return ChallengeCardState(
            badgeText: badgeText,
            showsCheckbox: showsCheckbox,
            showsRemainingDays: showsRemainingDays
        )
    }
    
    func reorderChallenges(from source: IndexSet, to destination: Int) {
        var updatedChallenges = challenges
        updatedChallenges.move(fromOffsets: source, toOffset: destination)
        
        // Update order
        for (index, challenge) in updatedChallenges.enumerated() {
            updatedChallenges[index] = challenge.clonedWith(order: index)
        }
        
        self.challenges = updatedChallenges
        
        Task {
            do {
                try await _challengesUseCase.updateOrders(challenges: updatedChallenges)
                await _syncChanges()
            } catch {
                onError(error, message: "Unable to update challenge order")
            }
        }
    }
    
    func showChallengeDetails(_ challenge: Challenge) {
        _actions.showChallengeDetails(challenge, referenceDate: targetDate)
    }
    
    func showHome() {
        _actions.showHome()
    }

    private func _updateAllCompletions(
        for challengeId: UUID,
        removing existing: ChallengeCompletion?,
        adding completion: ChallengeCompletion?
    ) {
        var completions = _allCompletionsByChallenge[challengeId] ?? []
        if let existing {
            completions.remove(existing)
        }
        if let completion {
            completions.insert(completion)
        }
        _allCompletionsByChallenge[challengeId] = completions
    }

    private func _loadAllCompletions(
        for challenges: [Challenge]
    ) async throws -> [UUID: Set<ChallengeCompletion>] {
        var result: [UUID: Set<ChallengeCompletion>] = [:]

        try await withThrowingTaskGroup(of: (UUID, Set<ChallengeCompletion>).self) { group in
            for challenge in challenges {
                let challengeId = challenge.id
                group.addTask {
                    let completions = try await self._challengesUseCase.getAllCompletions(forChallengeId: challengeId)
                    return (challengeId, completions)
                }
            }

            for try await (challengeId, completions) in group {
                result[challengeId] = completions
            }
        }

        return result
    }
    
    private func _syncChanges() async {
        reloadWidgets()
    }

    private func _refreshChallenges() async {
        do {
            let refreshedChallenges = try await _challengesUseCase.getChallenges()
            self.challenges = refreshedChallenges.sorted { $0.order < $1.order }
        } catch {
            logger.error("ChallengesViewModel: Failed to refresh challenges - \(error.localizedDescription)")
        }
    }
}
