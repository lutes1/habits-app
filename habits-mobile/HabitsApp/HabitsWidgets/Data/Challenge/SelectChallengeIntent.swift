//
//  SelectChallengeIntent.swift
//  HabitWidgetExtension
//

import AppIntents
import WidgetKit

struct SelectChallengeIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Select Challenge"
    static var description = IntentDescription("Choose a specific challenge to track in the widget.")

    @Parameter(title: "Challenge", optionsProvider: ChallengeOptionsProvider())
    var challenge: ChallengeEntity?

    static var parameterSummary: some ParameterSummary {
        Summary {
            \.$challenge
        }
    }

    init(challenge: ChallengeEntity? = nil) {
        self.challenge = challenge
    }

    init() {
        self.challenge = nil
    }
}

struct ChallengeOptionsProvider: DynamicOptionsProvider {
    func results() async throws -> [ChallengeEntity] {
        let query = ChallengeEntityQuery()
        return try await query.suggestedEntities()
    }

    func defaultResult() async -> ChallengeEntity? {
        return nil
    }
}
