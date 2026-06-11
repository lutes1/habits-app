import XCTest
@testable import Core
import Domain
import Shared
import Combine

final class ChallengesViewModelTests: XCTestCase, @unchecked Sendable {
    @MainActor
    func testCardStateLabelsForChallengesFromRepository() async {
        let pendingFailure = Challenge(
            id: UUID(),
            title: "Pending Failure",
            days: 7,
            state: .pendingFailure
        )
        let failed = Challenge(
            id: UUID(),
            title: "Failed",
            days: 7,
            state: .failed
        )
        let completed = Challenge(
            id: UUID(),
            title: "Completed",
            days: 7,
            state: .completed
        )

        let challengesUseCase = ChallengesUseCaseMock(
            challenges: [pendingFailure, failed, completed]
        )
        let viewModel = makeViewModel(challengesUseCase: challengesUseCase)

        let challenges = try? await challengesUseCase.getChallenges()
        XCTAssertEqual(challenges?.count, 3)

        let pendingFailureState = viewModel.cardState(for: pendingFailure)
        XCTAssertEqual(pendingFailureState.badgeText, LocalizedConstants.skippedDaysCount(1))
        XCTAssertTrue(pendingFailureState.showsCheckbox)
        XCTAssertTrue(pendingFailureState.showsRemainingDays)

        let failedState = viewModel.cardState(for: failed)
        XCTAssertEqual(failedState.badgeText, "Failed")
        XCTAssertFalse(failedState.showsCheckbox)
        XCTAssertFalse(failedState.showsRemainingDays)

        let completedState = viewModel.cardState(for: completed)
        XCTAssertEqual(completedState.badgeText, "Completed")
        XCTAssertFalse(completedState.showsCheckbox)
        XCTAssertFalse(completedState.showsRemainingDays)
    }

    @MainActor
    func testToggleChallengeCompletionRefetchesChallenges() async {
        let date = Date(timeIntervalSince1970: 1_725_600_000)
        let challengeId = UUID()
        let challenge = Challenge(
            id: challengeId,
            title: "Daily Challenge",
            days: 3,
            state: .created
        )
        let updatedChallenge = challenge.clonedWith(state: .completed)

        let challengesUseCase = ChallengesUseCaseMock(challenges: [challenge])
        await challengesUseCase.setChallengesAfterToggle([updatedChallenge])

        let viewModel = makeViewModel(challengesUseCase: challengesUseCase)
        viewModel.targetDate = date
        viewModel.challenges = [challenge]

        viewModel.toggleChallengeCompletion(for: challenge)

        await waitUntil(timeout: 1.0) { @Sendable @MainActor in
            await challengesUseCase.getChallengesCallCount > 0
        }

        let refreshCallCount = await challengesUseCase.getChallengesCallCount
        XCTAssertGreaterThan(refreshCallCount, 0)
        XCTAssertEqual(viewModel.challenges.first?.state, .completed)
    }

    @MainActor
    func testRemainingDaysVisibilityAndCountPerState() async {
        let referenceDate = Date(timeIntervalSince1970: 1_725_700_000)
        let calendar = Calendar.current
        let createdAt = calendar.date(byAdding: .day, value: -2, to: referenceDate) ?? referenceDate
        let pendingCreatedAt = calendar.date(byAdding: .day, value: -3, to: referenceDate) ?? referenceDate

        let created = Challenge(
            id: UUID(),
            title: "Created",
            createdAt: createdAt,
            days: 5,
            state: .created
        )
        let pendingFailure = Challenge(
            id: UUID(),
            title: "Pending",
            createdAt: pendingCreatedAt,
            days: 4,
            state: .pendingFailure
        )
        let failed = Challenge(id: UUID(), title: "Failed", days: 3, state: .failed)
        let completed = Challenge(id: UUID(), title: "Completed", days: 2, state: .completed)

        let createdCompletions: Set<ChallengeCompletion> = [
            ChallengeCompletion(id: UUID(), challengeId: created.id, date: createdAt, isCompleted: true),
            ChallengeCompletion(
                id: UUID(),
                challengeId: created.id,
                date: calendar.date(byAdding: .day, value: 1, to: referenceDate) ?? referenceDate,
                isCompleted: true
            )
        ]
        let pendingCompletions: Set<ChallengeCompletion> = [
            ChallengeCompletion(id: UUID(), challengeId: pendingFailure.id, date: referenceDate, isCompleted: false),
            ChallengeCompletion(
                id: UUID(),
                challengeId: pendingFailure.id,
                date: calendar.date(byAdding: .day, value: -1, to: referenceDate) ?? referenceDate,
                isCompleted: true
            )
        ]

        let challengesUseCase = ChallengesUseCaseMock(
            challenges: [created, pendingFailure, failed, completed],
            completionsByChallengeId: [
                created.id: createdCompletions,
                pendingFailure.id: pendingCompletions
            ]
        )
        let viewModel = makeViewModel(challengesUseCase: challengesUseCase)
        viewModel.targetDate = referenceDate

        await viewModel.loadLocalData()

        XCTAssertEqual(viewModel.getRemainingDays(for: created), 4)
        XCTAssertEqual(viewModel.getRemainingDays(for: pendingFailure), 1)

        XCTAssertTrue(viewModel.cardState(for: created).showsRemainingDays)
        XCTAssertTrue(viewModel.cardState(for: pendingFailure).showsRemainingDays)
        XCTAssertFalse(viewModel.cardState(for: failed).showsRemainingDays)
        XCTAssertFalse(viewModel.cardState(for: completed).showsRemainingDays)
    }

    @MainActor
    private func makeViewModel(
        challengesUseCase: ChallengesUseCaseProtocol = ChallengesUseCaseMock(),
        challengeDaysUseCase: ChallengeDaysUseCaseProtocol = ChallengeDaysUseCase()
    ) -> ChallengesViewModel {
        ChallengesViewModel(
            challengesUseCase: challengesUseCase,
            challengeDaysUseCase: challengeDaysUseCase,
            displayModeUseCase: DisplayModeUseCaseMock(),
            appConfiguration: AppConfigurationMock(),
            serverSyncUseCase: ServerSyncUseCaseMock(),
            analyticsService: AnalyticsServiceMock(),
            toastProvider: ToastProviderMock(),
            logger: AppLoggerMock()
        )
    }

    private func waitUntil(
        timeout: TimeInterval,
        condition: @escaping () async -> Bool
    ) async {
        let timeoutNanos = UInt64(timeout * 1_000_000_000)
        let interval: UInt64 = 50_000_000
        var elapsed: UInt64 = 0

        while elapsed < timeoutNanos {
            if await condition() {
                return
            }
            try? await Task.sleep(nanoseconds: interval)
            elapsed += interval
        }
    }
}

@MainActor
private final class DisplayModeUseCaseMock: DisplayModeUseCaseProtocol {
    var displayMode: DisplayMode
    var isEarlyMorning: Bool
    var targetDate: Date

    init(
        displayMode: DisplayMode = .today,
        isEarlyMorning: Bool = false,
        targetDate: Date = Date()
    ) {
        self.displayMode = displayMode
        self.isEarlyMorning = isEarlyMorning
        self.targetDate = targetDate
    }

    func getTargetDate() -> Date {
        targetDate
    }

    func setDisplayMode(_ mode: DisplayMode) {
        displayMode = mode
    }
}

private struct AppConfigurationMock: AppConfigurationProtocol {
    var enabledFeatures: Set<AppFeatures> = []

    func isEnabled(_ feature: AppFeatures) -> Bool {
        enabledFeatures.contains(feature)
    }
}

@MainActor
private final class ServerSyncUseCaseMock: ServerSyncUseCaseProtocol {
    var dataChanged: AnyPublisher<Void, Never> = Empty().eraseToAnyPublisher()

    func sync() async { }

    func triggerLocalChangesPushSync() async { }

    func triggerImmediatePushSync() async { }

    func performPullSync() async throws { }
}

private struct AppLoggerMock: AppLoggerProtocol {
    func error(_ message: String) { }
    func warning(_ message: String) { }
    func info(_ message: String) { }
    func disable() { }
}

private actor ChallengesUseCaseMock: ChallengesUseCaseProtocol {
    var challenges: [Challenge]
    var completionsByChallengeId: [UUID: Set<ChallengeCompletion>]
    var completionsByDate: [Date: Set<ChallengeCompletion>]
    var challengesAfterToggle: [Challenge]?
    var getChallengesCallCount: Int = 0

    init(
        challenges: [Challenge] = [],
        completionsByChallengeId: [UUID: Set<ChallengeCompletion>] = [:],
        completionsByDate: [Date: Set<ChallengeCompletion>] = [:]
    ) {
        self.challenges = challenges
        self.completionsByChallengeId = completionsByChallengeId
        self.completionsByDate = completionsByDate
    }

    func setChallengesAfterToggle(_ challenges: [Challenge]) {
        challengesAfterToggle = challenges
    }

    func updateOrInsert(challenge: Challenge) async throws {
        if let index = challenges.firstIndex(where: { $0.id == challenge.id }) {
            challenges[index] = challenge
        } else {
            challenges.append(challenge)
        }
    }

    func add(completion: ChallengeCompletion) async throws {
        var byChallenge = completionsByChallengeId[completion.challengeId] ?? []
        byChallenge.insert(completion)
        completionsByChallengeId[completion.challengeId] = byChallenge

        let key = dateKey(completion.date)
        var byDate = completionsByDate[key] ?? []
        byDate.insert(completion)
        completionsByDate[key] = byDate
    }

    func toggleCompletion(challengeId: UUID, date: Date) async throws -> ChallengeCompletion {
        let key = dateKey(date)
        var byChallenge = completionsByChallengeId[challengeId] ?? []
        var byDate = completionsByDate[key] ?? []

        if let existing = byChallenge.first(where: { Calendar.current.isDate($0.date, inSameDayAs: date) }) {
            byChallenge.remove(existing)
            byDate.remove(existing)
            let updated = existing.clonedWith(isCompleted: !existing.isCompleted)
            byChallenge.insert(updated)
            byDate.insert(updated)
            completionsByChallengeId[challengeId] = byChallenge
            completionsByDate[key] = byDate
            if let updatedChallenges = challengesAfterToggle {
                challenges = updatedChallenges
            }
            return updated
        }

        let completion = ChallengeCompletion(id: UUID(), challengeId: challengeId, date: date, isCompleted: true)
        byChallenge.insert(completion)
        byDate.insert(completion)
        completionsByChallengeId[challengeId] = byChallenge
        completionsByDate[key] = byDate
        if let updatedChallenges = challengesAfterToggle {
            challenges = updatedChallenges
        }
        return completion
    }

    func upsertCompletionIfNewer(_ completion: ChallengeCompletion) async throws { }

    func addStartRecord(_ record: ChallengeStartRecord) async throws { }

    func getChallenges() async throws -> [Challenge] {
        getChallengesCallCount += 1
        return challenges
    }

    func getArchivedChallenges() async throws -> [Challenge] {
        []
    }

    func getAllCompletions(forChallengeId challengeId: UUID) async throws -> Set<ChallengeCompletion> {
        completionsByChallengeId[challengeId] ?? []
    }

    func getCompletions(for date: Date) async throws -> Set<ChallengeCompletion> {
        completionsByDate[dateKey(date)] ?? []
    }

    func remove(completionWithId completionId: UUID) async throws { }

    func remove(challengeWithId challengeId: UUID) async throws {
        challenges.removeAll { $0.id == challengeId }
    }

    func archive(challengeWithId challengeId: UUID) async throws {
        if let index = challenges.firstIndex(where: { $0.id == challengeId }) {
            challenges[index] = challenges[index].clonedWith(isArchived: true)
        }
    }

    func updateOrders(challenges: [Challenge]) async throws {
        self.challenges = challenges
    }

    private func dateKey(_ date: Date) -> Date {
        Calendar.current.startOfDay(for: date)
    }
}
