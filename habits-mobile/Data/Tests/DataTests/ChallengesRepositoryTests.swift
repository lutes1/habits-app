//
//  ChallengesRepositoryTests.swift
//  DataTests
//
//  Created by Codex on 02.04.2026.
//

import XCTest
import SwiftData
import Domain
@testable import Data

final class ChallengesRepositoryTests: XCTestCase {
    private struct Harness {
        let repository: ChallengesRepository
        let calendar: Calendar
        let todayStart: Date
    }

    private func makeHarness() throws -> Harness {
        let schema = Schema([
            ChallengePersistenceModel.self,
            ChallengeCompletionPersistenceModel.self
        ])
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: configuration)
        let repository = ChallengesRepository(modelContainer: container)
        let calendar = Calendar.current
        let todayStart = calendar.startOfDay(for: Date())
        return Harness(repository: repository, calendar: calendar, todayStart: todayStart)
    }

    private func makeChallenge(
        id: UUID = UUID(),
        createdAt: Date,
        days: Int
    ) -> Challenge {
        Challenge(
            id: id,
            title: "Test Challenge",
            createdAt: createdAt,
            updatedAt: createdAt,
            days: days
        )
    }

    private func addCompletions(
        _ offsetsFromCreated: [Int],
        challengeId: UUID,
        createdAt: Date,
        calendar: Calendar,
        repository: ChallengesRepository
    ) async throws {
        for offset in offsetsFromCreated {
            guard let date = calendar.date(byAdding: .day, value: offset, to: createdAt) else {
                continue
            }
            let completion = ChallengeCompletion(
                id: UUID(),
                challengeId: challengeId,
                date: date,
                isCompleted: true,
                updatedAt: date
            )
            try await repository.add(completion: completion)
        }
    }

    private func assertState(
        _ expected: ChallengeState,
        for challengeId: UUID,
        repository: ChallengesRepository,
        file: StaticString = #filePath,
        line: UInt = #line
    ) async throws {
        let challenges = try await repository.getChallenges()
        guard let challenge = challenges.first(where: { $0.id == challengeId }) else {
            XCTFail("Challenge not found", file: file, line: line)
            return
        }
        XCTAssertEqual(challenge.state, expected, file: file, line: line)
    }

    func testCreatedState_whenCreatedToday_withoutCompletions() async throws {
        let harness = try makeHarness()
        let createdAt = harness.todayStart
        let challenge = makeChallenge(createdAt: createdAt, days: 5)

        try await harness.repository.updateOrInsert(challenge: challenge)

        try await assertState(.created, for: challenge.id, repository: harness.repository)
    }

    func testCreatedState_whenCreatedToday_withCompletionForToday() async throws {
        let harness = try makeHarness()
        let createdAt = harness.todayStart
        let challenge = makeChallenge(createdAt: createdAt, days: 5)

        try await harness.repository.updateOrInsert(challenge: challenge)
        try await addCompletions([0], challengeId: challenge.id, createdAt: createdAt, calendar: harness.calendar, repository: harness.repository)

        try await assertState(.created, for: challenge.id, repository: harness.repository)
    }

    func testCreatedState_whenCompletionsAreConsecutiveThroughYesterday() async throws {
        let harness = try makeHarness()
        let createdAt = harness.calendar.date(byAdding: .day, value: -2, to: harness.todayStart)!
        let challenge = makeChallenge(createdAt: createdAt, days: 5)

        try await harness.repository.updateOrInsert(challenge: challenge)
        try await addCompletions([0, 1], challengeId: challenge.id, createdAt: createdAt, calendar: harness.calendar, repository: harness.repository)

        try await assertState(.created, for: challenge.id, repository: harness.repository)
    }

    func testPendingFailure_whenCreatedYesterday_missingYesterdayCompletion() async throws {
        let harness = try makeHarness()
        let createdAt = harness.calendar.date(byAdding: .day, value: -1, to: harness.todayStart)!
        let challenge = makeChallenge(createdAt: createdAt, days: 5)

        try await harness.repository.updateOrInsert(challenge: challenge)

        try await assertState(.pendingFailure, for: challenge.id, repository: harness.repository)
    }

    func testPendingFailure_whenYesterdayMissing_butDayBeforeCompleted() async throws {
        let harness = try makeHarness()
        let createdAt = harness.calendar.date(byAdding: .day, value: -3, to: harness.todayStart)!
        let challenge = makeChallenge(createdAt: createdAt, days: 5)

        try await harness.repository.updateOrInsert(challenge: challenge)
        try await addCompletions([0, 1], challengeId: challenge.id, createdAt: createdAt, calendar: harness.calendar, repository: harness.repository)

        try await assertState(.pendingFailure, for: challenge.id, repository: harness.repository)
    }

    func testPendingCompletion_whenTodayIsLastRequiredDate_andPreviousDaysCompleted() async throws {
        let harness = try makeHarness()
        let createdAt = harness.calendar.date(byAdding: .day, value: -4, to: harness.todayStart)!
        let challenge = makeChallenge(createdAt: createdAt, days: 5)

        try await harness.repository.updateOrInsert(challenge: challenge)
        try await addCompletions([0, 1, 2, 3], challengeId: challenge.id, createdAt: createdAt, calendar: harness.calendar, repository: harness.repository)

        try await assertState(.pendingCompletion, for: challenge.id, repository: harness.repository)
    }

    func testCreated_whenOneDayLeftButTodayIsNotLastRequiredDate() async throws {
        let harness = try makeHarness()
        let createdAt = harness.calendar.date(byAdding: .day, value: -3, to: harness.todayStart)!
        let challenge = makeChallenge(createdAt: createdAt, days: 5)

        try await harness.repository.updateOrInsert(challenge: challenge)
        try await addCompletions([0, 1, 2, 3], challengeId: challenge.id, createdAt: createdAt, calendar: harness.calendar, repository: harness.repository)

        try await assertState(.created, for: challenge.id, repository: harness.repository)
    }

    func testCreated_whenTodayHasCompletionButChallengeNotOnLastRequiredDate() async throws {
        let harness = try makeHarness()
        let createdAt = harness.calendar.date(byAdding: .day, value: -2, to: harness.todayStart)!
        let challenge = makeChallenge(createdAt: createdAt, days: 5)

        try await harness.repository.updateOrInsert(challenge: challenge)
        try await addCompletions([0, 1, 2], challengeId: challenge.id, createdAt: createdAt, calendar: harness.calendar, repository: harness.repository)

        try await assertState(.created, for: challenge.id, repository: harness.repository)
    }

    func testFailed_whenYesterdayAndDayBeforeMissing() async throws {
        let harness = try makeHarness()
        let createdAt = harness.calendar.date(byAdding: .day, value: -3, to: harness.todayStart)!
        let challenge = makeChallenge(createdAt: createdAt, days: 5)

        try await harness.repository.updateOrInsert(challenge: challenge)

        try await assertState(.failed, for: challenge.id, repository: harness.repository)
    }

    func testFailed_whenDayBeforeMissingEvenIfYesterdayCompleted() async throws {
        let harness = try makeHarness()
        let createdAt = harness.calendar.date(byAdding: .day, value: -2, to: harness.todayStart)!
        let challenge = makeChallenge(createdAt: createdAt, days: 5)

        try await harness.repository.updateOrInsert(challenge: challenge)
        try await addCompletions([1], challengeId: challenge.id, createdAt: createdAt, calendar: harness.calendar, repository: harness.repository)

        try await assertState(.failed, for: challenge.id, repository: harness.repository)
    }

    func testFailed_whenEarlierPastDayMissingEvenIfRecentDaysCompleted() async throws {
        let harness = try makeHarness()
        let createdAt = harness.calendar.date(byAdding: .day, value: -5, to: harness.todayStart)!
        let challenge = makeChallenge(createdAt: createdAt, days: 7)

        try await harness.repository.updateOrInsert(challenge: challenge)
        try await addCompletions([0, 1, 3, 4], challengeId: challenge.id, createdAt: createdAt, calendar: harness.calendar, repository: harness.repository)

        try await assertState(.failed, for: challenge.id, repository: harness.repository)
    }

    func testCompleted_whenConsecutiveCompletionsCoverAllDaysEndingToday() async throws {
        let harness = try makeHarness()
        let createdAt = harness.calendar.date(byAdding: .day, value: -4, to: harness.todayStart)!
        let challenge = makeChallenge(createdAt: createdAt, days: 5)

        try await harness.repository.updateOrInsert(challenge: challenge)
        try await addCompletions([0, 1, 2, 3, 4], challengeId: challenge.id, createdAt: createdAt, calendar: harness.calendar, repository: harness.repository)

        try await assertState(.completed, for: challenge.id, repository: harness.repository)
    }

    func testCompleted_whenConsecutiveCompletionsInPastAfterChallengeWindow() async throws {
        let harness = try makeHarness()
        let createdAt = harness.calendar.date(byAdding: .day, value: -6, to: harness.todayStart)!
        let challenge = makeChallenge(createdAt: createdAt, days: 5)

        try await harness.repository.updateOrInsert(challenge: challenge)
        try await addCompletions([0, 1, 2, 3, 4], challengeId: challenge.id, createdAt: createdAt, calendar: harness.calendar, repository: harness.repository)

        try await assertState(.completed, for: challenge.id, repository: harness.repository)
    }
}
