//
//  ChallengeEntity.swift
//  HabitWidgetExtension
//

import AppIntents
import Foundation
import Domain
import Shared

struct ChallengeEntity: AppEntity {
    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Challenge"
    static var defaultQuery = ChallengeEntityQuery()

    var id: String
    var displayString: String

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(displayString)")
    }
}

struct ChallengeEntityQuery: EntityQuery {
    func entities(for identifiers: [String]) async throws -> [ChallengeEntity] {
        await WidgetSetup.setup()
        let repo = await DIContainer.shared.resolve(ChallengesRepositoryProtocol.self)
        let allChallenges = try await repo.getChallenges()

        return allChallenges
            .filter { identifiers.contains($0.id.uuidString) }
            .map { ChallengeEntity(id: $0.id.uuidString, displayString: $0.title) }
    }

    func suggestedEntities() async throws -> [ChallengeEntity] {
        await WidgetSetup.setup()
        let repo = await DIContainer.shared.resolve(ChallengesRepositoryProtocol.self)
        let allChallenges = try await repo.getChallenges()

        return allChallenges.map { ChallengeEntity(id: $0.id.uuidString, displayString: $0.title) }
    }
}
