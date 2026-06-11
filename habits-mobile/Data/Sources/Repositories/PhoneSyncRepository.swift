//
//  PhoneSyncRepository.swift
//  Data
//

import Foundation
import Domain
import Shared

/// Phone-side repository for watch synchronization
/// Handles sending data to watch via WatchConnectivityService
import Combine

@MainActor
final class PhoneSyncRepository: PhoneSyncRepositoryProtocol {
    private let watchConnectivityService: WatchConnectivityServiceProtocol
    private let habitsUseCases: HabitsUseCasesProtocol
    private let logger: AppLoggerProtocol
    
    private let _watchCompletionSubject = PassthroughSubject<HabitCompletion, Never>()
    private var cancellables = Set<AnyCancellable>()
    
    var watchCompletionPublisher: AnyPublisher<HabitCompletion, Never> {
        _watchCompletionSubject.eraseToAnyPublisher()
    }
    
    init(
        watchConnectivityService: WatchConnectivityServiceProtocol,
        habitsUseCases: HabitsUseCasesProtocol,
        logger: AppLoggerProtocol
    ) {
        self.watchConnectivityService = watchConnectivityService
        self.habitsUseCases = habitsUseCases
        self.logger = logger
        
        // Subscribe to watch completions from service
        watchConnectivityService.watchCompletionPublisher
            .sink { [weak self] completion in
                self?.handleWatchCompletionReceived(completion)
            }
            .store(in: &cancellables)
    }
    
    func activate() {
        watchConnectivityService.activate()
        logger.info("PhoneSyncRepository: Watch connectivity activated")
    }
    
    func syncHabits(_ habits: [Habit]) {
        watchConnectivityService.syncHabits(habits)
        logger.info("PhoneSyncRepository: Synced \(habits.count) habits to watch")
    }
    
    func syncCompletion(_ completion: HabitCompletion) {
        watchConnectivityService.syncCompletion(completion)
        logger.info("PhoneSyncRepository: Synced completion for habit \(completion.habitId)")
    }
    
    func syncCompletions(_ completions: [HabitCompletion], for date: Date, displayMode: String?) {
        watchConnectivityService.syncCompletions(completions, for: date, displayMode: displayMode)
        logger.info("PhoneSyncRepository: Synced \(completions.count) completions to watch")
    }
    
    func deleteHabit(habitId: UUID) {
        watchConnectivityService.deleteHabit(habitId: habitId)
        logger.info("PhoneSyncRepository: Deleted habit \(habitId) on watch")
    }
    
    func syncDisplayMode(_ mode: String) {
        watchConnectivityService.syncDisplayMode(mode)
        logger.info("PhoneSyncRepository: Synced display mode '\(mode)' to watch")
    }
    
    func requestFullSync() {
        watchConnectivityService.requestFullSync()
        logger.info("PhoneSyncRepository: Requested full sync from watch")
    }
    
    // MARK: - Private Handlers
    
    private func handleWatchCompletionReceived(_ completion: HabitCompletion) {
        logger.info("PhoneSyncRepository: Received completion from watch - habitId: \(completion.habitId), isCompleted: \(completion.isCompleted)")
        
        Task { [weak self] in
            do {
                // Upsert the completion if it's newer
                try await self?.habitsUseCases.upsertCompletionIfNewer(completion)
                // Notify observers
                self?._watchCompletionSubject.send(completion)
            } catch {
                self?.logger.error("PhoneSyncRepository: Failed to process watch completion - \(error.localizedDescription)")
            }
        }
    }
}
