//
//  LocalChallengesDataRepositoryProtocol.swift
//  Domain
//
//  Created by Antigravity on 07.12.2025.
//

import Foundation

protocol LocalChallengesDataRepositoryProtocol: Actor {
    func fetchAllChallenges() async throws -> [ChallengePersistenceModel]
    func fetchModifiedChallenges(since timestamp: Date?) async throws -> [ChallengePersistenceModel]
    func fetchModifiedChallengeCompletions(since timestamp: Date?) async throws -> [ChallengeCompletionPersistenceModel]
    
    func upsertChallenge(_ apiModel: ChallengeApiModel) async throws
    func upsertChallengeCompletion(_ apiModel: ChallengeCompletionApiModel) async throws
    func deleteChallengeCompletion(byId id: String) async throws
    
    // For pull sync check
    func fetchChallenge(byId id: String) async throws -> ChallengePersistenceModel?
    func fetchChallengeCompletion(byId id: String) async throws -> ChallengeCompletionPersistenceModel?
    func fetchChallengeCompletionsForToday() async throws -> [ChallengeCompletionPersistenceModel]
    
    func saveChanges() async throws
}
