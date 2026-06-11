import XCTest
@testable import Domain

final class ChallengeDaysUseCaseTests: XCTestCase {
    func testRemainingDaysUsesLatestCompletionWithinWindow() {
        let calendar = Calendar.current
        let createdAt = calendar.date(from: DateComponents(year: 2025, month: 9, day: 1, hour: 10))!
        let referenceDate = calendar.date(from: DateComponents(year: 2025, month: 9, day: 5, hour: 20))!

        let completions: Set<ChallengeCompletion> = [
            ChallengeCompletion(id: UUID(), challengeId: UUID(), date: calendar.date(from: DateComponents(year: 2025, month: 9, day: 1, hour: 8))!, isCompleted: true),
            ChallengeCompletion(id: UUID(), challengeId: UUID(), date: calendar.date(from: DateComponents(year: 2025, month: 9, day: 3, hour: 12))!, isCompleted: true),
            ChallengeCompletion(id: UUID(), challengeId: UUID(), date: calendar.date(from: DateComponents(year: 2025, month: 9, day: 6, hour: 9))!, isCompleted: true)
        ]

        let useCase = ChallengeDaysUseCase()
        let remaining = useCase.remainingDays(
            challengeDays: 5,
            createdAt: createdAt,
            completions: completions,
            referenceDate: referenceDate
        )

        XCTAssertEqual(remaining, 2)
    }

    func testRemainingDaysIgnoresCompletionsAfterReferenceDate() {
        let calendar = Calendar.current
        let createdAt = calendar.date(from: DateComponents(year: 2025, month: 9, day: 1, hour: 10))!
        let referenceDate = calendar.date(from: DateComponents(year: 2025, month: 9, day: 3, hour: 8))!

        let completions: Set<ChallengeCompletion> = [
            ChallengeCompletion(id: UUID(), challengeId: UUID(), date: calendar.date(from: DateComponents(year: 2025, month: 9, day: 4, hour: 9))!, isCompleted: true)
        ]

        let useCase = ChallengeDaysUseCase()
        let remaining = useCase.remainingDays(
            challengeDays: 5,
            createdAt: createdAt,
            completions: completions,
            referenceDate: referenceDate
        )

        XCTAssertEqual(remaining, 5)
    }
}
