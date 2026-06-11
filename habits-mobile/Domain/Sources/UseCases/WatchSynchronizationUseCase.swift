//
//  WatchSynchronizationUseCase.swift
//  Domain
//

import Foundation
import Shared
import Combine

@MainActor
public protocol WatchSynchronizationUseCaseProtocol: AnyObject {
    var onWatchCompletionChanged: (() -> Void)? { get set }

    func syncHabits() async
    func syncCompletion(_ completion: HabitCompletion)
    func syncCompletions(date: Date) async
    func deleteHabit(habitId: UUID)
    func syncDisplayMode(_ mode: String)
}

@MainActor
final class WatchSynchronizationUseCase: WatchSynchronizationUseCaseProtocol {
    private let habitsRepository: HabitsRepositoryProtocol
    private let localStorageRepository: LocalStorageRepositoryProtocol
    private let phoneSyncRepository: PhoneSyncRepositoryProtocol
    private let logger: AppLoggerProtocol

    public var onWatchCompletionChanged: (() -> Void)?

    private var cancellables = Set<AnyCancellable>()

    init(
        habitsRepository: HabitsRepositoryProtocol,
        localStorageRepository: LocalStorageRepositoryProtocol,
        phoneSyncRepository: PhoneSyncRepositoryProtocol,
        appConfig: AppConfigurationProtocol,
        logger: AppLoggerProtocol
    ) {
        self.habitsRepository = habitsRepository
        self.localStorageRepository = localStorageRepository
        self.phoneSyncRepository = phoneSyncRepository
        self.logger = logger

        if appConfig.isEnabled(.watchSync) {
            phoneSyncRepository.activate()
            setupWatchCompletionHandler()
        }
    }

    private func setupWatchCompletionHandler() {
        phoneSyncRepository.watchCompletionPublisher
            .sink { [weak self] completion in
                Task { @MainActor in
                    await self?.handleWatchCompletion(completion)
                }
            }
            .store(in: &cancellables)
    }

    private func handleWatchCompletion(_ completion: HabitCompletion) async {
        do {
            try await habitsRepository.upsertCompletionIfNewer(completion)
            logger.info("WatchSynchronizationUseCase: Updated completion from Watch - isCompleted: \(completion.isCompleted)")

            // Notify observers that completion changed
            onWatchCompletionChanged?()
        } catch {
            logger.error("WatchSynchronizationUseCase: Failed to handle watch completion - \(error.localizedDescription)")
        }
    }

    func syncHabits() async {
        do {
            let habits = try await habitsRepository.getActiveHabits()
            phoneSyncRepository.syncHabits(habits)
            logger.info("WatchSynchronizationUseCase: Synced \(habits.count) habits to Watch")
        } catch {
            logger.error("WatchSynchronizationUseCase: Failed to sync habits - \(error.localizedDescription)")
        }
    }

    func syncCompletion(_ completion: HabitCompletion) {
        phoneSyncRepository.syncCompletion(completion)
        logger.info("WatchSynchronizationUseCase: Synced individual completion to Watch - habitId: \(completion.habitId), isCompleted: \(completion.isCompleted)")
    }

    func syncCompletions(date: Date) async {
        do {
            let completions = try await habitsRepository.getCompletions(for: date)
            let displayMode = localStorageRepository.getEarlyMorningDisplayMode()
            phoneSyncRepository.syncCompletions(Array(completions), for: date, displayMode: displayMode)
            logger.info("WatchSynchronizationUseCase: Synced \(completions.count) completions to Watch for date \(date)")
        } catch {
            logger.error("WatchSynchronizationUseCase: Failed to sync completions - \(error.localizedDescription)")
        }
    }

    func deleteHabit(habitId: UUID) {
        phoneSyncRepository.deleteHabit(habitId: habitId)
        logger.info("WatchSynchronizationUseCase: Deleted habit \(habitId) on Watch")
    }

    func syncDisplayMode(_ mode: String) {
        phoneSyncRepository.syncDisplayMode(mode)
        logger.info("WatchSynchronizationUseCase: Synced display mode '\(mode)' to Watch")
    }
}
