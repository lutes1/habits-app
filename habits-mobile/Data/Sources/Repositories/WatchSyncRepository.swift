//
//  WatchSyncRepository.swift
//  Data
//

import Foundation
import Domain
import Shared

/// Watch-side repository for phone synchronization
/// Handles receiving data from phone and sending updates to phone
import Combine

@MainActor
final class WatchSyncRepository: NSObject, WatchSyncRepositoryProtocol {
    private let watchConnectivityService: WatchConnectivityServiceProtocol
    private let habitsUseCases: HabitsUseCasesProtocol
    private let displayModeUseCase: DisplayModeUseCaseProtocol
    private let logger: AppLoggerProtocol
    
    private let _dataUpdatedSubject = PassthroughSubject<Void, Never>()
    private var cancellables = Set<AnyCancellable>()
    
    var dataUpdatedPublisher: AnyPublisher<Void, Never> {
        _dataUpdatedSubject.eraseToAnyPublisher()
    }
    
    init(
        watchConnectivityService: WatchConnectivityServiceProtocol,
        habitsUseCases: HabitsUseCasesProtocol,
        displayModeUseCase: DisplayModeUseCaseProtocol,
        logger: AppLoggerProtocol
    ) {
        self.watchConnectivityService = watchConnectivityService
        self.habitsUseCases = habitsUseCases
        self.displayModeUseCase = displayModeUseCase
        self.logger = logger
        super.init()
        
        // Subscribe to messages from watch connectivity service
        watchConnectivityService.messagePublisher
            .sink { [weak self] message in
                Task { [weak self] in
                    await self?.handleMessage(message)
                }
            }
            .store(in: &cancellables)
    }
    
    func activate() {
        watchConnectivityService.activate()
        logger.info("WatchSyncRepository: Watch connectivity activated")
    }
    
    func syncCompletionToPhone(_ completion: HabitCompletion) {
        let message: [String: Any] = [
            "type": WatchSyncMessage.watchCompletionSync.rawValue,
            "habitId": completion.habitId.uuidString,
            "date": completion.date.timeIntervalSince1970,
            "isCompleted": completion.isCompleted,
            "updatedAt": completion.updatedAt.timeIntervalSince1970
        ]
        
        watchConnectivityService.sendMessage(message)
        logger.info("WatchSyncRepository: Synced completion to iPhone for habit \(completion.habitId)")
    }
    
    func handleMessage(_ message: [String: Any]) async {
        guard let type = message["type"] as? String else { return }
        
        switch type {
        case WatchSyncMessage.habitsUpdated.rawValue:
            await handleHabitsUpdate(message)
            
        case WatchSyncMessage.completionToggled.rawValue:
            await handleCompletionToggle(message)
            
        case WatchSyncMessage.displayModeChanged.rawValue:
            handleDisplayModeChange(message)
            
        case WatchSyncMessage.syncCompletions.rawValue:
            await handleSyncCompletions(message)
            
        case WatchSyncMessage.habitDeleted.rawValue:
            await handleHabitDeleted(message)
            
        default:
            logger.info("WatchSyncRepository: Unknown message type: \(type)")
            break
        }
    }
    
    // MARK: - Private Message Handlers
    
    private func handleHabitsUpdate(_ message: [String: Any]) async {
        guard let habitsData = message["habits"] as? [[String: Any]] else {
            logger.error("WatchSyncRepository: Invalid habits update message")
            return
        }
        
        do {
            for habitData in habitsData {
                guard let idString = habitData["id"] as? String,
                      let id = UUID(uuidString: idString),
                      let title = habitData["title"] as? String,
                      let order = habitData["order"] as? Int else {
                    logger.error("WatchSyncRepository: Invalid habit data in update")
                    continue
                }
                
                let description = habitData["description"] as? String
                
                let habit = Habit(
                    id: id,
                    title: title,
                    description: description,
                    order: order
                )
                
                try await habitsUseCases.updateOrInsert(habit: habit)
            }
            
            logger.info("WatchSyncRepository: Synced \(habitsData.count) habits from iPhone")
            _dataUpdatedSubject.send()
        } catch {
            logger.error("WatchSyncRepository: Failed to sync habits from iPhone - \(error.localizedDescription)")
        }
    }
    
    private func handleCompletionToggle(_ message: [String: Any]) async {
        guard let habitIdString = message["habitId"] as? String,
              let habitId = UUID(uuidString: habitIdString),
              let dateInterval = message["date"] as? TimeInterval,
              let isCompleted = message["isCompleted"] as? Bool,
              let updatedAtInterval = message["updatedAt"] as? TimeInterval else {
            logger.error("WatchSyncRepository: Invalid completion toggle message")
            return
        }
        
        let date = Date(timeIntervalSince1970: dateInterval)
        let updatedAt = Date(timeIntervalSince1970: updatedAtInterval)
        
        let completion = HabitCompletion(
            id: UUID(),
            habitId: habitId,
            date: date,
            isCompleted: isCompleted,
            updatedAt: updatedAt
        )
        
        do {
            try await habitsUseCases.upsertCompletionIfNewer(completion)
            logger.info("WatchSyncRepository: Updated completion from iPhone")
            _dataUpdatedSubject.send()
        } catch {
            logger.error("WatchSyncRepository: Failed to handle completion toggle from iPhone - \(error.localizedDescription)")
        }
    }
    
    private func handleDisplayModeChange(_ message: [String: Any]) {
        guard let modeString = message["mode"] as? String,
              let mode = DisplayMode(rawValue: modeString) else {
            logger.error("WatchSyncRepository: Invalid display mode message")
            return
        }
        
        displayModeUseCase.setDisplayMode(mode)
        logger.info("WatchSyncRepository: Updated display mode to \(modeString)")
        _dataUpdatedSubject.send()
    }
    
    private func handleSyncCompletions(_ message: [String: Any]) async {
        guard let completionsData = message["completions"] as? [[String: Any]],
              let _ = message["targetDate"] as? TimeInterval else {
            logger.error("WatchSyncRepository: Invalid sync completions message")
            return
        }
        
        // Store display mode if present
        if let modeString = message["displayMode"] as? String,
           let mode = DisplayMode(rawValue: modeString) {
            displayModeUseCase.setDisplayMode(mode)
        }
        
        do {
            // 1. Get all current completions for this date
            let targetDate = Date(timeIntervalSince1970: message["targetDate"] as? TimeInterval ?? Date().timeIntervalSince1970)
            let currentCompletions = try await habitsUseCases.getCompletions(for: targetDate)
            
            // 2. Identify incoming IDs
            var incomingIds: Set<UUID> = []
            
            // Upsert incoming completions using conflict resolution
            for completionData in completionsData {
                guard let idString = completionData["id"] as? String,
                      let id = UUID(uuidString: idString),
                      let habitIdString = completionData["habitId"] as? String,
                      let habitId = UUID(uuidString: habitIdString),
                      let dateInterval = completionData["date"] as? TimeInterval,
                      let isCompleted = completionData["isCompleted"] as? Bool,
                      let updatedAtInterval = completionData["updatedAt"] as? TimeInterval else {
                    logger.error("WatchSyncRepository: Invalid completion data in sync")
                    continue
                }
                
                incomingIds.insert(id)
                
                let date = Date(timeIntervalSince1970: dateInterval)
                let updatedAt = Date(timeIntervalSince1970: updatedAtInterval)
                let completion = HabitCompletion(
                    id: id,
                    habitId: habitId,
                    date: date,
                    isCompleted: isCompleted,
                    updatedAt: updatedAt
                )
                
                try await habitsUseCases.upsertCompletionIfNewer(completion)
            }
            
            // 3. Delete completions that are present locally but missing from incoming data
            // (meaning they were deleted on the phone)
            for currentCompletion in currentCompletions {
                if !incomingIds.contains(currentCompletion.id) {
                    try await habitsUseCases.remove(completionWithId: currentCompletion.id)
                    logger.info("WatchSyncRepository: Removing obsolete completion \(currentCompletion.id)")
                }
            }
            
            logger.info("WatchSyncRepository: Synced \(completionsData.count) completions from iPhone")
            _dataUpdatedSubject.send()
        } catch {
            logger.error("WatchSyncRepository: Failed to sync completions from iPhone - \(error.localizedDescription)")
        }
    }
    
    private func handleHabitDeleted(_ message: [String: Any]) async {
        guard let habitIdString = message["habitId"] as? String,
              let habitId = UUID(uuidString: habitIdString) else {
            logger.error("WatchSyncRepository: Invalid habit deleted message")
            return
        }
        
        do {
            try await habitsUseCases.remove(habitWithId: habitId)
            logger.info("WatchSyncRepository: Deleted habit \(habitId) from watch")
            _dataUpdatedSubject.send()
        } catch {
            logger.error("WatchSyncRepository: Failed to delete habit from watch - \(error.localizedDescription)")
        }
    }
}
