//
//  ChallengeDaysUseCase.swift
//  Domain
//

import Foundation

public protocol ChallengeDaysUseCaseProtocol {
    func remainingDays(
        challenge: Challenge,
        completions: Set<ChallengeCompletion>,
        referenceDate: Date
    ) -> Int

    func remainingDays(
        challengeDays: Int,
        createdAt: Date,
        completions: Set<ChallengeCompletion>,
        referenceDate: Date
    ) -> Int

    func skippedDays(
        challenge: Challenge,
        completions: Set<ChallengeCompletion>,
        referenceDate: Date
    ) -> Int
}

public final class ChallengeDaysUseCase: ChallengeDaysUseCaseProtocol {
    public init() {}

    public func remainingDays(
        challenge: Challenge,
        completions: Set<ChallengeCompletion>,
        referenceDate: Date
    ) -> Int {
        remainingDays(
            challengeDays: challenge.days,
            createdAt: challenge.createdAt,
            completions: completions,
            referenceDate: referenceDate
        )
    }

    public func remainingDays(
        challengeDays: Int,
        createdAt: Date,
        completions: Set<ChallengeCompletion>,
        referenceDate: Date
    ) -> Int {
        guard challengeDays > 0 else {
            return 0
        }

        let calendar = Calendar.current
        let createdStart = calendar.startOfDay(for: createdAt)
        let referenceStart = calendar.startOfDay(for: referenceDate)

        guard let endDate = calendar.date(byAdding: .day, value: challengeDays - 1, to: createdStart) else {
            return 0
        }

        let latestCompletionDate = completions
            .filter { $0.isCompleted }
            .map { calendar.startOfDay(for: $0.date) }
            .filter { $0 >= createdStart && $0 <= endDate && $0 <= referenceStart }
            .max()

        guard let latestCompletionDate else {
            return challengeDays
        }

        let remaining = calendar.dateComponents([.day], from: latestCompletionDate, to: endDate).day ?? 0
        return max(0, remaining)
    }

    public func skippedDays(
        challenge: Challenge,
        completions: Set<ChallengeCompletion>,
        referenceDate: Date
    ) -> Int {
        guard challenge.days > 0 else {
            return 0
        }

        let calendar = Calendar.current
        let startDate = calendar.startOfDay(for: challenge.createdAt)
        let referenceStart = calendar.startOfDay(for: referenceDate)
        guard let endDate = calendar.date(byAdding: .day, value: challenge.days - 1, to: startDate) else {
            return 0
        }
        guard let yesterday = calendar.date(byAdding: .day, value: -1, to: referenceStart) else {
            return 0
        }

        let windowEnd = min(endDate, yesterday)
        guard windowEnd >= startDate else {
            return 0
        }

        let completedDays = Set(
            completions
                .filter { $0.isCompleted }
                .map { calendar.startOfDay(for: $0.date) }
        )

        var skipped = 0
        var currentDate = startDate
        while currentDate <= windowEnd {
            if completedDays.contains(currentDate) == false {
                skipped += 1
            }
            guard let nextDate = calendar.date(byAdding: .day, value: 1, to: currentDate) else {
                break
            }
            currentDate = nextDate
        }

        return skipped
    }
}
