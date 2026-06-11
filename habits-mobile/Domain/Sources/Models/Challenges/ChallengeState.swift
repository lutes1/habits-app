//
//  ChallengeState.swift
//  Domain
//
//  Created by AI on 22.04.2025.
//

import Foundation

public enum ChallengeState: String, Codable, Sendable {
    case created
    case completed
    case pendingCompletion
    case pendingFailure
    case failed
}
