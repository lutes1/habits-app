//
//  ServerSyncUseCase.swift
//  Domain
//
//  Created by Claude Code on 19.11.2025.
//

import Foundation
import Shared
import Combine

@MainActor
public protocol ServerSyncUseCaseProtocol: Sendable, AnyObject {
    /// Perform full sync (pull + push)
    func sync() async

    /// Trigger a push of local changes immediately (debounced)
    func triggerLocalChangesPushSync() async
    
    /// Trigger a push of local changes immediately (bypassing debounce)
    func triggerImmediatePushSync() async

    /// Perform pull sync only
    func performPullSync() async throws
    
    /// Publisher that emits when data has changed due to sync
    var dataChanged: AnyPublisher<Void, Never> { get }
}

@MainActor
public final class ServerSyncUseCase: ServerSyncUseCaseProtocol {
    private let _syncRepository: SyncRepositoryProtocol
    private let _logger: AppLoggerProtocol


    
    private let _dataChangedSubject = PassthroughSubject<Void, Never>()
    public var dataChanged: AnyPublisher<Void, Never> {
        _dataChangedSubject.eraseToAnyPublisher()
    }

    public init(
        syncRepository: SyncRepositoryProtocol,
        logger: AppLoggerProtocol
    ) {
        _syncRepository = syncRepository
        _logger = logger
    }

    public func sync() async {
        _logger.info("ServerSyncUseCase: Starting full sync...")

        do {
            try await _syncRepository.performFullSync()
            _logger.info("ServerSyncUseCase: Full sync completed successfully")
            _dataChangedSubject.send()
        } catch {
            _logger.error("ServerSyncUseCase: Full sync failed - \(error.localizedDescription)")
        }
    }

    public func triggerLocalChangesPushSync() async {
        // Debounce could be added here if needed, but for now we push immediately
        _logger.info("ServerSyncUseCase: Triggering local changes push sync...")
        await _syncRepository.triggerLocalChangesPushSync()
        _logger.info("ServerSyncUseCase: Push triggered successfully")
    }

    public func triggerImmediatePushSync() async {
        _logger.info("ServerSyncUseCase: Triggering immediate push sync...")
        await _syncRepository.triggerImmediatePushSync()
        _logger.info("ServerSyncUseCase: Immediate push triggered successfully")
    }

    public func performPullSync() async throws {
        _logger.info("ServerSyncUseCase: Pulling server changes...")

        do {
            try await _syncRepository.pullServerChanges()
            _logger.info("ServerSyncUseCase: Pull completed successfully")
            _dataChangedSubject.send()
        } catch {
            _logger.error("ServerSyncUseCase: Pull failed - \(error.localizedDescription)")
            throw error
        }
    }
}
