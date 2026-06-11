//
//  SyncRepository.swift
//  Data
//
//  Created by Claude Code on 19.11.2025.
//

import Foundation
import SwiftData
import Combine
import Domain

actor SyncRepository: SyncRepositoryProtocol {
    private let _habitsApi: HabitsApiProtocol
    private let _localStorageRepository: LocalStorageRepositoryProtocol
    private let _localDataRepository: LocalHabitsDataRepositoryProtocol
    private let _localChallengesRepository: LocalChallengesDataRepositoryProtocol
    private let _secureStorageRepository: SecureStorageRepositoryProtocol

    private let _pushSubject = PassthroughSubject<Void, Never>()
    private var _cancellables = Set<AnyCancellable>()

    private let _lastPushTimestampKey = "lastPushTimestamp"

    init(
        habitsApi: HabitsApiProtocol,
        localStorageRepository: LocalStorageRepositoryProtocol,
        localDataRepository: LocalHabitsDataRepositoryProtocol,
        localChallengesRepository: LocalChallengesDataRepositoryProtocol,
        secureStorageRepository: SecureStorageRepositoryProtocol
    ) {
        _habitsApi = habitsApi
        _localStorageRepository = localStorageRepository
        _localDataRepository = localDataRepository
        _localChallengesRepository = localChallengesRepository
        _secureStorageRepository = secureStorageRepository
        
        Task {
            await initialize()
        }
    }
    
    func initialize() {
        let cancellable = _pushSubject
            .debounce(for: .seconds(1), scheduler: DispatchQueue.main)
            .sink { [weak self] _ in
                Task { [weak self] in
                    try? await self?._performPushLocalChanges()
                }
            }
        
        _cancellables.insert(cancellable)
    }

    // MARK: - Public Interface
    func performFullSync() async throws {
        // 1. Push local changes first
        try await _performPushLocalChanges()

        // 2. Pull server changes
        try await pullServerChanges()
    }
    
    func getLastPushTimestamp() async -> Date? {
        await MainActor.run {
            try? _localStorageRepository.get(key: _lastPushTimestampKey)
        }
    }

    func saveLastPushTimestamp(_ timestamp: Date) async {
        await MainActor.run {
            try? _localStorageRepository.set(timestamp, for: _lastPushTimestampKey)
        }
    }

    func triggerLocalChangesPushSync() async {
        print("SyncRepository: Triggering local changes push ----")
        _pushSubject.send()
    }

    func triggerImmediatePushSync() async {
        print("SyncRepository: Triggering immediate push (bypassing debounce) ----")
        try? await _performPushLocalChanges()
    }

    private func _performPushLocalChanges() async throws {
        let userId = await self._secureStorageRepository.getUserId()
        guard let userId else {
            print("SyncRepository: No userId available, skipping push")
            return
        }
        
        let lastPush = await getLastPushTimestamp()
        
        // Fetch modified items since last push
        let habits = try await _localDataRepository.fetchModifiedHabits(since: lastPush)
        let completions = try await _localDataRepository.fetchModifiedCompletions(since: lastPush)
        let challenges = try await _localChallengesRepository.fetchModifiedChallenges(since: lastPush)
        let challengeCompletions = try await _localChallengesRepository.fetchModifiedChallengeCompletions(since: lastPush)

        if habits.isEmpty && completions.isEmpty && challenges.isEmpty && challengeCompletions.isEmpty {
            print("SyncRepository: No local changes to push")
            return
        }

        print("SyncRepository: Pushing \(habits.count) habits, \(completions.count) completions, \(challenges.count) challenges, \(challengeCompletions.count) challenge completions (since: \(String(describing: lastPush)))")

        // Convert to API models
        let habitApiModels = habits.map { HabitApiModel(from: $0) }
        let completionApiModels = completions.map { HabitCompletionApiModel(from: $0) }
        let challengeApiModels = challenges.map { ChallengeApiModel(from: $0) }
        let challengeCompletionApiModels = challengeCompletions.map { ChallengeCompletionApiModel(from: $0) }

        // Push to server
        let request = SyncPushRequest(
            userId: userId,
            habits: habitApiModels,
            habitCompletions: completionApiModels,
            challenges: challengeApiModels,
            challengeCompletions: challengeCompletionApiModels
        )

        do {
            let response = try await _habitsApi.pushSync(request: request)
            print("SyncRepository: Push successful, conflicts: \(response.conflicts.count), accepted: \(response.accepted.count)")

            // Handle conflicts - server wins
            try await _handleConflicts(response.conflicts)

            // Save push timestamp - use current time as we've successfully pushed everything up to now
            await saveLastPushTimestamp(Date())
        } catch {
            print("SyncRepository: Push failed with error: \(error)")
            print("SyncRepository: Error details: \(String(describing: error))")
            throw error
        }
    }

    // MARK: - Private Helpers

    func pullServerChanges() async throws {
        let userId = await self._secureStorageRepository.getUserId()
        guard let userId else {
            print("SyncRepository: No userId available, skipping pull")
            return
        }

        print("SyncRepository: Pulling changes from server...")

        do {
            // 1. Fetch local data for today
            let localHabits = try await _localDataRepository.fetchHabitsForToday()
            let localCompletions = try await _localDataRepository.fetchCompletionsForToday()

            let allLocalChallenges = try await _localChallengesRepository.fetchAllChallenges()
            let localChallengeCompletions = try await _localChallengesRepository.fetchChallengeCompletionsForToday()

            // 2. Create request
            let habitVersions = localHabits.map { 
                SyncEntityVersion(id: $0.id.uuidString, updatedAt: $0.updatedAt.iso8601WithMilliseconds) 
            }
            
            let completionVersions = localCompletions.map {
                SyncEntityVersion(id: $0.id.uuidString, updatedAt: $0.updatedAt.iso8601WithMilliseconds)
            }
            
            let challengeVersions = allLocalChallenges.map {
                SyncEntityVersion(id: $0.id.uuidString, updatedAt: $0.updatedAt.iso8601WithMilliseconds)
            }
            
            let challengeCompletionVersions = localChallengeCompletions.map {
                 SyncEntityVersion(id: $0.id.uuidString, updatedAt: $0.updatedAt.iso8601WithMilliseconds)
            }
            
            let request = SyncPullRequest(
                userId: userId,
                habits: habitVersions,
                habitCompletions: completionVersions,
                challenges: challengeVersions,
                challengeCompletions: challengeCompletionVersions
            )

            // 3. Fetch from server
            let response = try await _habitsApi.pullSync(request: request)

            print("SyncRepository: Pull successful, received \(response.habits.count) habits, \(response.habitCompletions.count) completions, \(response.challenges.count) challenges, \(response.challengeCompletions.count) challenge completions")

            // 4. Update local database with server data
            try await _applyServerChanges(response)
        } catch {
            print("SyncRepository: Pull failed with error: \(error)")
            print("SyncRepository: Error details: \(String(describing: error))")
            throw error
        }
    }

    private func _applyServerChanges(_ response: SyncPullResponse) async throws {
        // Apply habits
        for habitApiModel in response.habits {
            try await _localDataRepository.upsertHabit(habitApiModel)
        }

        // Apply completions
        for completionApiModel in response.habitCompletions {
            try await _localDataRepository.upsertCompletion(completionApiModel)
        }
        
        // Apply challenges
        for challengeApiModel in response.challenges {
            try await _localChallengesRepository.upsertChallenge(challengeApiModel)
        }
        
        // Apply challenge completions
        for challengeCompletionApiModel in response.challengeCompletions {
            try await _localChallengesRepository.upsertChallengeCompletion(challengeCompletionApiModel)
        }

        try await _localDataRepository.saveChanges()
        try await _localChallengesRepository.saveChanges()
    }

    private func _handleConflicts(_ conflicts: [SyncConflict]) async throws {
        for conflict in conflicts {
            switch conflict.entity {
            case .habit(let habitApiModel):
                try await _localDataRepository.upsertHabit(habitApiModel)
            case .completion(let completionApiModel):
                // Upsert the server's winning completion
                try await _localDataRepository.upsertCompletion(completionApiModel)
                
                // If the conflict ID differs from the entity ID, delete the local copy
                if conflict.entityId != completionApiModel.id {
                    try await _localDataRepository.deleteCompletion(byId: conflict.entityId)
                }
            case .challenge(let challengeApiModel):
                try await _localChallengesRepository.upsertChallenge(challengeApiModel)
            case .challengeCompletion(let completionApiModel):
                try await _localChallengesRepository.upsertChallengeCompletion(completionApiModel)
                
                if conflict.entityId != completionApiModel.id {
                    try await _localChallengesRepository.deleteChallengeCompletion(byId: conflict.entityId)
                }
            }
        }

        try await _localDataRepository.saveChanges()
        try await _localChallengesRepository.saveChanges()
    }
}
