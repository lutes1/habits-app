//
//  ChallengeWidgetProvider.swift
//  HabitWidgetExtension
//

import WidgetKit
import Domain
import Shared
import Foundation

struct ChallengeWidgetProvider: AppIntentTimelineProvider {
    typealias Intent = SelectChallengeIntent
    typealias Entry = ChallengeWidgetEntry

    func placeholder(in context: Context) -> ChallengeWidgetEntry {
        let today = Date()
        let calendar = Calendar.current
        let completedDays: Set<Int> = [
            calendar.component(.day, from: calendar.date(byAdding: .day, value: -6, to: today)!),
            calendar.component(.day, from: calendar.date(byAdding: .day, value: -4, to: today)!),
            calendar.component(.day, from: calendar.date(byAdding: .day, value: -2, to: today)!)
        ]

        return ChallengeWidgetEntry(
            date: today,
            challengeId: UUID().uuidString,
            challengeTitle: "30 Days of Code",
            challengeState: .created,
            isCompletedToday: false,
            remainingDays: 12,
            skippedDays: 2,
            completedDays: completedDays,
            firstEntryDate: calendar.date(byAdding: .day, value: -12, to: today)
        )
    }

    func snapshot(for configuration: SelectChallengeIntent, in context: Context) async -> ChallengeWidgetEntry {
        await _getEntry(for: configuration, in: context)
    }

    func timeline(for configuration: SelectChallengeIntent, in context: Context) async -> Timeline<ChallengeWidgetEntry> {
        let entry = await _getEntry(for: configuration, in: context)

        // Update at midnight
        let calendar = Calendar.current
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: Date())!
        let midnight = calendar.startOfDay(for: tomorrow)

        return Timeline(entries: [entry], policy: .after(midnight))
    }

    private func _getEntry(for configuration: SelectChallengeIntent, in context: Context) async -> ChallengeWidgetEntry {
        await WidgetSetup.setup()

        let today = Date()
        let calendar = Calendar.current

        guard let challengeIdString = configuration.challenge?.id,
              let challengeId = UUID(uuidString: challengeIdString) else {
            return ChallengeWidgetEntry(
                date: today,
                challengeId: nil,
                challengeTitle: nil,
                challengeState: nil,
                isCompletedToday: false,
                remainingDays: 0,
                skippedDays: 0,
                completedDays: [],
                firstEntryDate: nil
            )
        }

        let challengesUseCase = await DIContainer.shared.resolve(ChallengesUseCaseProtocol.self)
        let challengeDaysUseCase = await DIContainer.shared.resolve(ChallengeDaysUseCaseProtocol.self)
        
        do {
            let challenges = try await challengesUseCase.getChallenges()
            guard let challenge = challenges.first(where: { $0.id == challengeId }) else {
                return placeholder(in: context)
            }
            
            let allCompletions = try await challengesUseCase.getAllCompletions(forChallengeId: challengeId)
            
            let remainingDays = challengeDaysUseCase.remainingDays(
                challenge: challenge,
                completions: allCompletions,
                referenceDate: today
            )
            let skippedDays = 0 // Not used in the UI anymore, but keeping for backward compatibility
            
            let isCompletedToday = allCompletions.contains { completion in
                calendar.isDate(completion.date, inSameDayAs: today) && completion.isCompleted
            }

            let monthCompletedDays: Set<Int> = Set(allCompletions.compactMap { completion in
                guard completion.isCompleted,
                      calendar.isDate(completion.date, equalTo: today, toGranularity: .month) else {
                    return nil
                }
                return calendar.component(.day, from: completion.date)
            })

            let monthFormatter = DateFormatter()
            monthFormatter.dateFormat = "MMMM"
            let monthName = monthFormatter.string(from: today)
            
            return ChallengeWidgetEntry(
                date: today,
                challengeId: challengeIdString,
                challengeTitle: challenge.title,
                challengeState: challenge.state,
                isCompletedToday: isCompletedToday,
                remainingDays: remainingDays,
                skippedDays: skippedDays,
                monthName: monthName,
                completedDays: monthCompletedDays,
                firstEntryDate: challenge.createdAt
            )
        } catch {
            return placeholder(in: context)
        }
    }
}
