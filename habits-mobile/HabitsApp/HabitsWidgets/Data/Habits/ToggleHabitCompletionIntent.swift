//
//  ToggleHabitCompletionIntent.swift
//  HabitWidgetExtension
//

import AppIntents
import SwiftData
import Foundation
import WidgetKit
import Domain
import Shared

struct ToggleHabitCompletionIntent: AppIntent {
    static var title: LocalizedStringResource = "Toggle Habit Completion"
    
    @Parameter(title: "Habit ID")
    var habitId: String

    @Parameter(title: "Date")
    var dateString: String?
    
    @MainActor
    func perform() async throws -> some IntentResult {
        await WidgetSetup.setup()

        let habitId = UUID(uuidString: self.habitId)!

        // Parse date if provided, otherwise use current date based on display mode
        let date: Date?
        if let dateString = self.dateString {
            let formatter = ISO8601DateFormatter()
            date = formatter.date(from: dateString)
        } else {
            date = nil
        }

        // Delegate to use case which uses repository's toggleCompletion
        try await HabitCompletionsUpdateUseCase().execute(
            for: habitId,
            date: date
        )

        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}
