//
//  HabitCompletionsUpdateUseCase.swift
//  Habits
//
//  Created by Petru Lutenco on 10/12/25.
//

import Foundation
import Shared
import Domain
import os

class HabitCompletionsUpdateUseCase {
    func execute(for habitId: UUID, date: Date? = nil) async throws {
        let logger = Logger(subsystem: "HabitonWidget", category: "HabitonWidget")
        logger.info("______ ENTERED HabitCompletionsUpdateUseCase execute ________")
        
        await WidgetSetup.setup()
        
        // Resolve UseCase instead of Repo
        let habitsUseCase = await DIContainer.shared.resolve(HabitsUseCasesProtocol.self)
        let displayModeUseCase = await DIContainer.shared.resolve(DisplayModeUseCaseProtocol.self)
        
        let targetDate: Date
        if let date = date {
            targetDate = date
        } else {
            targetDate = await displayModeUseCase.getTargetDate()
        }
        
        logger.info("______ targetDate = \(targetDate) ________")

        do {
            _ = try await habitsUseCase.toggleCompletion(habitId: habitId, date: targetDate)
            
            logger.info("______ toggled completion via UseCase = \(targetDate) ________")
        } catch {
            logger.error("ERROR WHILE TOGGLING, \(error)")
        }
        
        logger.info("________ DONE HabitCompletionsUpdateUseCase.execute _________")
    }
}
