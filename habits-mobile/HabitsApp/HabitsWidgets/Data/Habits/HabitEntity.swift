//
//  HabitEntity.swift
//  HabitWidgetExtension
//

import AppIntents
import Foundation
import Domain
import Shared

struct HabitEntity: AppEntity {
    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Habit"
    static var defaultQuery = HabitEntityQuery()

    var id: String
    var displayString: String

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(displayString)")
    }
}

struct HabitEntityQuery: EntityQuery {
    func entities(for identifiers: [String]) async throws -> [HabitEntity] {
        await WidgetSetup.setup()
        let repo = await DIContainer.shared.resolve(HabitsRepositoryProtocol.self)
        let allHabits = try await repo.getActiveHabits()

        return allHabits
            .filter { identifiers.contains($0.id.uuidString) }
            .map { HabitEntity(id: $0.id.uuidString, displayString: $0.title) }
    }

    func suggestedEntities() async throws -> [HabitEntity] {
        await WidgetSetup.setup()
        let repo = await DIContainer.shared.resolve(HabitsRepositoryProtocol.self)
        let allHabits = try await repo.getActiveHabits()

        return allHabits.map { HabitEntity(id: $0.id.uuidString, displayString: $0.title) }
    }
}
