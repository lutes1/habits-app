import Foundation
import SwiftData
import Shared

final class LegacyStoreMigrationHelper {
    private let logger: AppLoggerProtocol
    private let userDefaults: UserDefaults
    private let targetContainer: ModelContainer
    private let schema: Schema
    private let currentDatabaseUsageType: DatabseUsageType
    private let _legacyAppGroupIdentifier = "group.petrulutenco.hobitonapp"

    init(
        logger: AppLoggerProtocol,
        userDefaults: UserDefaults,
        targetContainer: ModelContainer,
        schema: Schema,
        currentDatabaseUsageType: DatabseUsageType,
    ) {
        self.logger = logger
        self.userDefaults = userDefaults
        self.targetContainer = targetContainer
        self.schema = schema
        self.currentDatabaseUsageType = currentDatabaseUsageType
    }

    func migrate() {
        guard currentDatabaseUsageType == .production else {
            return
        }

        guard userDefaults.bool(forKey: StorageKeys.legacyStoreMigrationCompleted) == false else {
            return
        }

        do {
            let targetHasData = try _hasAnyRecords(in: targetContainer)
            if targetHasData {
                userDefaults.setValue(true, forKey: StorageKeys.legacyStoreMigrationCompleted)
                logger.info("Skipping legacy store migration because target store already has data.")
                return
            }

            let legacyConfiguration = ModelConfiguration(
                groupContainer: .identifier(_legacyAppGroupIdentifier),
                cloudKitDatabase: .automatic
            )
            let legacyContainer = try ModelContainer(for: schema, configurations: legacyConfiguration)
            let legacyHasData = try _hasAnyRecords(in: legacyContainer)
            if legacyHasData == false {
                userDefaults.setValue(true, forKey: StorageKeys.legacyStoreMigrationCompleted)
                logger.info("Skipping legacy store migration because legacy store is empty.")
                return
            }

            let counts = try _copyLegacyData(from: legacyContainer, to: targetContainer)
            userDefaults.setValue(true, forKey: StorageKeys.legacyStoreMigrationCompleted)
            logger.info(
                """
                Legacy store migration completed. \
                habits=\(counts.habits), habitCompletions=\(counts.habitCompletions), \
                challenges=\(counts.challenges), challengeCompletions=\(counts.challengeCompletions)
                """
            )
        } catch {
            logger.error("Legacy store migration failed: \(error)")
        }
    }

    private func _hasAnyRecords(in container: ModelContainer) throws -> Bool {
        let context = ModelContext(container)
        let habits = try context.fetch(FetchDescriptor<HabitPersistenceModel>())
        if habits.isEmpty == false {
            return true
        }

        let habitCompletions = try context.fetch(FetchDescriptor<HabitCompletionPersistenceModel>())
        if habitCompletions.isEmpty == false {
            return true
        }

        let challenges = try context.fetch(FetchDescriptor<ChallengePersistenceModel>())
        if challenges.isEmpty == false {
            return true
        }

        let challengeCompletions = try context.fetch(FetchDescriptor<ChallengeCompletionPersistenceModel>())
        if challengeCompletions.isEmpty == false {
            return true
        }

        let startRecords = try context.fetch(FetchDescriptor<ChallengeStartRecordPersistenceModel>())
        return startRecords.isEmpty == false
    }

    private func _copyLegacyData(
        from sourceContainer: ModelContainer,
        to targetContainer: ModelContainer
    ) throws -> LegacyMigrationCounts {
        let sourceContext = ModelContext(sourceContainer)
        let targetContext = ModelContext(targetContainer)
        var counts = LegacyMigrationCounts()

        let existingHabitIds = Set(try targetContext.fetch(FetchDescriptor<HabitPersistenceModel>()).map(\.id))
        let legacyHabits = try sourceContext.fetch(FetchDescriptor<HabitPersistenceModel>())
        for legacyHabit in legacyHabits where existingHabitIds.contains(legacyHabit.id) == false {
            let migratedHabit = HabitPersistenceModel(
                id: legacyHabit.id,
                title: legacyHabit.title,
                description: legacyHabit.habitDescription,
                createdAt: legacyHabit.createdAt,
                order: legacyHabit.order,
                activeDaysRaw: legacyHabit.activeDaysRaw,
                updatedAt: legacyHabit.updatedAt,
                isSoftDeleted: legacyHabit.isSoftDeleted,
                deletedAt: legacyHabit.deletedAt,
                isArchived: legacyHabit.isArchived
            )
            targetContext.insert(migratedHabit)
            counts.habits += 1
        }

        let existingHabitCompletionIds = Set(try targetContext.fetch(FetchDescriptor<HabitCompletionPersistenceModel>()).map(\.id))
        let legacyHabitCompletions = try sourceContext.fetch(FetchDescriptor<HabitCompletionPersistenceModel>())
        for legacyCompletion in legacyHabitCompletions where existingHabitCompletionIds.contains(legacyCompletion.id) == false {
            let migratedCompletion = HabitCompletionPersistenceModel(
                id: legacyCompletion.id,
                habitId: legacyCompletion.habitId,
                date: legacyCompletion.date,
                isCompleted: legacyCompletion.isCompleted,
                updatedAt: legacyCompletion.updatedAt,
                isSoftDeleted: legacyCompletion.isSoftDeleted,
                deletedAt: legacyCompletion.deletedAt
            )
            targetContext.insert(migratedCompletion)
            counts.habitCompletions += 1
        }

        let existingChallengeIds = Set(try targetContext.fetch(FetchDescriptor<ChallengePersistenceModel>()).map(\.id))
        let legacyChallenges = try sourceContext.fetch(FetchDescriptor<ChallengePersistenceModel>())
        for legacyChallenge in legacyChallenges where existingChallengeIds.contains(legacyChallenge.id) == false {
            let migratedChallenge = ChallengePersistenceModel(
                id: legacyChallenge.id,
                title: legacyChallenge.title,
                description: legacyChallenge.challengeDescription,
                reward: legacyChallenge.reward,
                createdAt: legacyChallenge.createdAt,
                order: legacyChallenge.order,
                days: legacyChallenge.days,
                isArchived: legacyChallenge.isArchived,
                originChallengeId: legacyChallenge.originChallengeId,
                updatedAt: legacyChallenge.updatedAt,
                isSoftDeleted: legacyChallenge.isSoftDeleted,
                deletedAt: legacyChallenge.deletedAt
            )
            targetContext.insert(migratedChallenge)
            counts.challenges += 1
        }

        let existingChallengeCompletionIds = Set(try targetContext.fetch(FetchDescriptor<ChallengeCompletionPersistenceModel>()).map(\.id))
        let legacyChallengeCompletions = try sourceContext.fetch(FetchDescriptor<ChallengeCompletionPersistenceModel>())
        for legacyCompletion in legacyChallengeCompletions where existingChallengeCompletionIds.contains(legacyCompletion.id) == false {
            let migratedCompletion = ChallengeCompletionPersistenceModel(
                id: legacyCompletion.id,
                challengeId: legacyCompletion.challengeId,
                date: legacyCompletion.date,
                isCompleted: legacyCompletion.isCompleted,
                updatedAt: legacyCompletion.updatedAt,
                isSoftDeleted: legacyCompletion.isSoftDeleted,
                deletedAt: legacyCompletion.deletedAt
            )
            targetContext.insert(migratedCompletion)
            counts.challengeCompletions += 1
        }

        if counts.total > 0 {
            try targetContext.save()
        }

        return counts
    }

    private struct LegacyMigrationCounts {
        var habits: Int = 0
        var habitCompletions: Int = 0
        var challenges: Int = 0
        var challengeCompletions: Int = 0

        var total: Int {
            habits + habitCompletions + challenges + challengeCompletions
        }
    }
}
