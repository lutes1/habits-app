//
//  HabitWidgetProvider.swift
//  HabitWidgetExtension
//

import WidgetKit
import SwiftData
import Shared
import Domain
import Data

struct HabitWidgetProvider: TimelineProvider {
    func placeholder(in context: Context) -> HabitWidgetEntry {
        HabitWidgetEntry(
            date: Date(),
            habits: [
                WidgetHabit(
                    habit: Habit(id: UUID(), title: "Exercise")
                )
            ]
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (HabitWidgetEntry) -> Void) {
        Task {
            await WidgetSetup.setup()
            let entry = try await HabitCompletionsUseCase().execute()
            completion(entry)
        }
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<HabitWidgetEntry>) -> Void) {
        Task {
            await WidgetSetup.setup()
            
            let appConfiguration = await DIContainer.shared.resolve(AppConfigurationProtocol.self)
            if appConfiguration.isEnabled(.remoteSync) {
                let syncRepository = await DIContainer.shared.resolve(SyncRepositoryProtocol.self)
                
                do {
                    try await syncRepository.pullServerChanges()
                } catch {
                    print("______ FAILED TO FETCH NEW SERVER CHANGES ________")
                }
            }
            
            let entry = try await HabitCompletionsUseCase().execute()

            let now = Date()
            let nextUpdateDate = Calendar.current.date(byAdding: .minute, value: 15, to: now)!

            let timeline = Timeline(entries: [entry], policy: .after(nextUpdateDate))
            completion(timeline)
        }
    }
}
