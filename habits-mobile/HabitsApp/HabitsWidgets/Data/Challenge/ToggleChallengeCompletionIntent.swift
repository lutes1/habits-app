//
//  ToggleChallengeCompletionIntent.swift
//  HabitWidgetExtension
//

import AppIntents
import SwiftData
import Foundation
import WidgetKit
import Domain
import Shared

struct ToggleChallengeCompletionIntent: AppIntent {
    static var title: LocalizedStringResource = "Toggle Challenge Completion"
    
    @Parameter(title: "Challenge ID")
    var challengeId: String

    @Parameter(title: "Date")
    var dateString: String?
    
    @MainActor
    func perform() async throws -> some IntentResult {
        await WidgetSetup.setup()

        guard let challengeUUID = UUID(uuidString: self.challengeId) else {
            return .result()
        }

        // Parse date if provided, otherwise use current date
        let date: Date
        if let dateString = self.dateString {
            let formatter = ISO8601DateFormatter()
            date = formatter.date(from: dateString) ?? Date()
        } else {
            date = Date()
        }

        let useCase = DIContainer.shared.resolve(ChallengesUseCaseProtocol.self)
        _ = try? await useCase.toggleCompletion(challengeId: challengeUUID, date: date)

        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}
