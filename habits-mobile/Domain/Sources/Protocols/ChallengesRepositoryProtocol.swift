//
//  ChallengesRepositoryProtocol.swift
//  Domain
//
//  Created by AI on 22.04.2025.
//

import Foundation

public protocol ChallengesRepositoryProtocol: Actor {
    func updateOrInsert(challenge: Challenge) async throws
    func add(completion: ChallengeCompletion) async throws
    func toggleCompletion(challengeId: UUID, date: Date) async throws -> ChallengeCompletion
    func upsertCompletionIfNewer(_ completion: ChallengeCompletion) async throws
    func getChallenges() async throws -> [Challenge]
    func getArchivedChallenges() async throws -> [Challenge]
    func getCompletions(for date: Date) async throws -> Set<ChallengeCompletion>
    func getAllCompletions(forChallengeId: UUID) async throws -> Set<ChallengeCompletion>
    func addStartRecord(_ record: ChallengeStartRecord) async throws
    func remove(completionWithId: UUID) async throws
    func remove(challengeWithId: UUID) async throws
    func archive(challengeWithId: UUID) async throws
}
