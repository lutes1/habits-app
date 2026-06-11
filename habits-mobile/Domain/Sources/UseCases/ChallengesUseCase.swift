//
//  ChallengesUseCase.swift
//  Domain
//
//  Created by AI on 22.04.2025.
//

import Foundation

public protocol ChallengesUseCaseProtocol: Actor {
    func updateOrInsert(challenge: Challenge) async throws
    func add(completion: ChallengeCompletion) async throws
    func toggleCompletion(challengeId: UUID, date: Date) async throws -> ChallengeCompletion
    func upsertCompletionIfNewer(_ completion: ChallengeCompletion) async throws

    func getChallenges() async throws -> [Challenge]
    func getArchivedChallenges() async throws -> [Challenge]
    func getAllCompletions(forChallengeId: UUID) async throws -> Set<ChallengeCompletion>
    func getCompletions(for date: Date) async throws -> Set<ChallengeCompletion>
    func addStartRecord(_ record: ChallengeStartRecord) async throws

    func remove(completionWithId: UUID) async throws
    func remove(challengeWithId: UUID) async throws
    func archive(challengeWithId: UUID) async throws
    func updateOrders(challenges: [Challenge]) async throws
}

actor ChallengesUseCase: ChallengesUseCaseProtocol {
    
    private let _challengesRepository: ChallengesRepositoryProtocol
    private let _serverSyncUseCase: ServerSyncUseCaseProtocol
    private let _appConfiguration: AppConfigurationProtocol
    
    init(
        challengesRepository: ChallengesRepositoryProtocol,
        serverSyncUseCase: ServerSyncUseCaseProtocol,
        appConfiguration: AppConfigurationProtocol
    ) {
        _challengesRepository = challengesRepository
        _serverSyncUseCase = serverSyncUseCase
        _appConfiguration = appConfiguration
    }
    
    func getChallenges() async throws -> [Challenge] {
        try await _challengesRepository.getChallenges()
    }

    func getArchivedChallenges() async throws -> [Challenge] {
        try await _challengesRepository.getArchivedChallenges()
    }
    
    func getAllCompletions(forChallengeId challengeId: UUID) async throws -> Set<ChallengeCompletion> {
        try await _challengesRepository.getAllCompletions(forChallengeId: challengeId)
    }
    
    func getCompletions(for date: Date) async throws -> Set<ChallengeCompletion> {
        try await _challengesRepository.getCompletions(for: date)
    }

    func addStartRecord(_ record: ChallengeStartRecord) async throws {
        try await _challengesRepository.addStartRecord(record)
        await _triggerLocalChangesPushSyncIfEnabled()
    }
    
    func updateOrInsert(challenge: Challenge) async throws {
        try await _challengesRepository.updateOrInsert(challenge: challenge)
        await _triggerLocalChangesPushSyncIfEnabled()
    }
    
    func add(completion: ChallengeCompletion) async throws {
        try await _challengesRepository.add(completion: completion)
        await _triggerLocalChangesPushSyncIfEnabled()
    }

    func toggleCompletion(challengeId: UUID, date: Date) async throws -> ChallengeCompletion {
        let result = try await _challengesRepository.toggleCompletion(challengeId: challengeId, date: date)
        await _triggerLocalChangesPushSyncIfEnabled()
        return result
    }

    func upsertCompletionIfNewer(_ completion: ChallengeCompletion) async throws {
        try await _challengesRepository.upsertCompletionIfNewer(completion)
        await _triggerLocalChangesPushSyncIfEnabled()
    }

    func remove(completionWithId completionId: UUID) async throws {
        try await _challengesRepository.remove(completionWithId: completionId)
        await _triggerLocalChangesPushSyncIfEnabled()
    }
    
    func remove(challengeWithId challengeId: UUID) async throws {
        try await _challengesRepository.remove(challengeWithId: challengeId)
        await _triggerLocalChangesPushSyncIfEnabled()
    }

    func archive(challengeWithId challengeId: UUID) async throws {
        try await _challengesRepository.archive(challengeWithId: challengeId)
        await _triggerLocalChangesPushSyncIfEnabled()
    }
    
    private func _triggerLocalChangesPushSyncIfEnabled() async {
        if _appConfiguration.isEnabled(.remoteSync) {
            await _serverSyncUseCase.triggerLocalChangesPushSync()
        }
    }
    
    func updateOrders(challenges: [Challenge]) async throws {
        for challenge in challenges {
            try await _challengesRepository.updateOrInsert(challenge: challenge)
        }
        await _triggerLocalChangesPushSyncIfEnabled()
    }
}
