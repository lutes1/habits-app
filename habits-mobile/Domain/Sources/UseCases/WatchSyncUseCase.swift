//
//  WatchSyncUseCase.swift
//  Domain
//

import Foundation
import Shared
import PublicInitialiserMacro
import Combine

@MainActor
final class WatchSyncUseCase: WatchSyncUseCaseProtocol {
    private let watchSyncRepository: WatchSyncRepositoryProtocol
    private let secureStorageRepository: SecureStorageRepositoryProtocol
    private let logger: AppLoggerProtocol
    
    init(
        watchSyncRepository: WatchSyncRepositoryProtocol,
        secureStorageRepository: SecureStorageRepositoryProtocol,
        logger: AppLoggerProtocol
    ) {
        self.watchSyncRepository = watchSyncRepository
        self.secureStorageRepository = secureStorageRepository
        self.logger = logger
    }

    var dataUpdatedPublisher: AnyPublisher<Void, Never> {
        watchSyncRepository.dataUpdatedPublisher
    }

    func setupWatchConnectivity() {
        watchSyncRepository.activate()
        logger.info("WatchSyncUseCase: Watch connectivity activated")
    }

    func syncCompletionToPhone(completion: HabitCompletion) {
        watchSyncRepository.syncCompletionToPhone(completion)
        logger.info("WatchSyncUseCase: Synced completion to phone for habit \(completion.habitId)")
    }
    
    func isLoggedIn() async -> Bool {
        let userId = await secureStorageRepository.getUserId()
        return userId != nil
    }
}
