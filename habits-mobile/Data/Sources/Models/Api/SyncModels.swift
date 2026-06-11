//
//  SyncModels.swift
//  Data
//
//  Created by Claude Code on 19.11.2025.
//

import Foundation

// MARK: - Push Sync

/// Request model for POST /sync/push
struct SyncPushRequest: Codable {
    let userId: String
    let habits: [HabitApiModel]
    let habitCompletions: [HabitCompletionApiModel]
    let challenges: [ChallengeApiModel]
    let challengeCompletions: [ChallengeCompletionApiModel]
}

/// Response model for POST /sync/push
struct SyncPushResponse: Codable {
    let timestamp: String
    let conflicts: [SyncConflict]
    let accepted: [SyncAccepted]
}

struct SyncConflict: Codable {
    let entityType: String // "Habit", "HabitCompletion", "Challenge", "ChallengeCompletion"
    let entityId: String
    let clientUpdatedAt: String
    let serverUpdatedAt: String
    let resolution: String // "server_wins"
    let entity: ConflictEntity

    enum CodingKeys: String, CodingKey {
        case entityType, entityId, clientUpdatedAt, serverUpdatedAt, resolution, entity
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        entityType = try container.decode(String.self, forKey: .entityType)
        entityId = try container.decode(String.self, forKey: .entityId)
        clientUpdatedAt = try container.decode(String.self, forKey: .clientUpdatedAt)
        serverUpdatedAt = try container.decode(String.self, forKey: .serverUpdatedAt)
        resolution = try container.decode(String.self, forKey: .resolution)

        if entityType == "Habit" {
            let habit = try container.decode(HabitApiModel.self, forKey: .entity)
            entity = .habit(habit)
        } else if entityType == "HabitCompletion" {
            let completion = try container.decode(HabitCompletionApiModel.self, forKey: .entity)
            entity = .completion(completion)
        } else if entityType == "Challenge" {
            let challenge = try container.decode(ChallengeApiModel.self, forKey: .entity)
            entity = .challenge(challenge)
        } else if entityType == "ChallengeCompletion" {
            let completion = try container.decode(ChallengeCompletionApiModel.self, forKey: .entity)
            entity = .challengeCompletion(completion)
        } else {
            throw DecodingError.dataCorruptedError(
                forKey: .entityType,
                in: container,
                debugDescription: "Unknown entity type: \(entityType)"
            )
        }
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(entityType, forKey: .entityType)
        try container.encode(entityId, forKey: .entityId)
        try container.encode(clientUpdatedAt, forKey: .clientUpdatedAt)
        try container.encode(serverUpdatedAt, forKey: .serverUpdatedAt)
        try container.encode(resolution, forKey: .resolution)

        switch entity {
        case .habit(let habit):
            try container.encode(habit, forKey: .entity)
        case .completion(let completion):
            try container.encode(completion, forKey: .entity)
        case .challenge(let challenge):
            try container.encode(challenge, forKey: .entity)
        case .challengeCompletion(let completion):
            try container.encode(completion, forKey: .entity)
        }
    }
}

enum ConflictEntity: Codable {
    case habit(HabitApiModel)
    case completion(HabitCompletionApiModel)
    case challenge(ChallengeApiModel)
    case challengeCompletion(ChallengeCompletionApiModel)
    
    // Custom Codable implementation removed as decoding is handled by SyncConflict
    // We keep Codable conformance to satisfy compiler if needed, but we don't rely on it for polymorphic decoding
    
    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        // This is a fallback if decoded directly, but SyncConflict handles the logic
        if let habit = try? container.decode(HabitApiModel.self) {
            self = .habit(habit)
        } else if let completion = try? container.decode(HabitCompletionApiModel.self) {
            self = .completion(completion)
        } else if let challenge = try? container.decode(ChallengeApiModel.self) {
            self = .challenge(challenge)
        } else if let completion = try? container.decode(ChallengeCompletionApiModel.self) {
            self = .challengeCompletion(completion)
        } else {
            throw DecodingError.dataCorrupted(
                DecodingError.Context(
                    codingPath: decoder.codingPath,
                    debugDescription: "Could not decode conflict entity (fallback)"
                )
            )
        }
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        switch self {
        case .habit(let habit):
            try container.encode(habit)
        case .completion(let completion):
            try container.encode(completion)
        case .challenge(let challenge):
            try container.encode(challenge)
        case .challengeCompletion(let completion):
            try container.encode(completion)
        }
    }
}

struct SyncAccepted: Codable {
    let entityType: String
    let entityId: String
}

// MARK: - Pull Sync

/// Request model for POST /sync/pull
struct SyncPullRequest: Codable {
    let userId: String
    let habits: [SyncEntityVersion]
    let habitCompletions: [SyncEntityVersion]
    let challenges: [SyncEntityVersion]
    let challengeCompletions: [SyncEntityVersion]
}

struct SyncEntityVersion: Codable {
    let id: String
    let updatedAt: String
}

/// Response model for POST /sync/pull
struct SyncPullResponse: Codable {
    let timestamp: String
    let habits: [HabitApiModel]
    let habitCompletions: [HabitCompletionApiModel]
    let challenges: [ChallengeApiModel]
    let challengeCompletions: [ChallengeCompletionApiModel]
}

