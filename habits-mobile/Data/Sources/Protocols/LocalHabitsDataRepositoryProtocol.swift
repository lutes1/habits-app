import Foundation
import SwiftData
import Domain

/// Protocol for local SwiftData operations during sync
protocol LocalHabitsDataRepositoryProtocol: Actor {
    func fetchAllHabits() async throws -> [HabitPersistenceModel]
    func fetchModifiedHabits(since: Date?) async throws -> [HabitPersistenceModel]
    func fetchHabitsForToday() async throws -> [HabitPersistenceModel]
    
    func fetchAllCompletions() async throws -> [HabitCompletionPersistenceModel]
    func fetchModifiedCompletions(since: Date?) async throws -> [HabitCompletionPersistenceModel]
    func fetchCompletionsForToday() async throws -> [HabitCompletionPersistenceModel]
    func upsertHabit(_ apiModel: HabitApiModel) throws
    func upsertCompletion(_ apiModel: HabitCompletionApiModel) throws
    func deleteCompletion(byId id: String) throws
    func saveChanges() throws
}
