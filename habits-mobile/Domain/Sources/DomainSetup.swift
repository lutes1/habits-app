//
//  DomainRegisterer.swift
//  Habits.Domain
//
//  Created by Petru Lutenco on 06.11.2023.
//

import Foundation
import Shared
import PublicInitialiserMacro

@PublicInitialiser
public class DomainSetup : RegistererProtocol {
    public func setup(with container: DIContainer) {
        _setupCommon(with: container)
        DIContainer.shared.register(AppUpdateUseCaseProtocol.self, with: AppUpdateUseCase.init, scope: .singleton)
        
        #if os(iOS)
        DIContainer.shared.register(WatchSynchronizationUseCaseProtocol.self, with: WatchSynchronizationUseCase.init, scope: .singleton)
        #endif
    }
    
    public func setupForWatch(with container: DIContainer) {
        _setupCommon(with: container)
        #if os(watchOS)
        // Register WatchSyncUseCase for watch app
        DIContainer.shared.register(WatchSyncUseCaseProtocol.self, with: WatchSyncUseCase.init, scope: .singleton)
        #endif
    }
    
    public func setupForWidgets(with container: DIContainer) async {
        _setupCommon(with: container)
    }
    
    private func _setupCommon(with container: DIContainer) {
        _registerConfiguration(in: container)
        DIContainer.shared.register(HabitsUseCasesProtocol.self, with: HabitsUseCases.init, scope: .singleton)
        DIContainer.shared.register(DisplayModeUseCaseProtocol.self, with: DisplayModeUseCase.init, scope: .singleton)
        DIContainer.shared.register(ServerSyncUseCaseProtocol.self, with: ServerSyncUseCase.init, scope: .singleton)
        DIContainer.shared.register(ChallengesUseCaseProtocol.self, with: ChallengesUseCase.init, scope: .singleton)
        DIContainer.shared.register(ChallengeDaysUseCaseProtocol.self, with: ChallengeDaysUseCase.init, scope: .singleton)
        DIContainer.shared.register(CalendarDaysUseCaseProtocol.self, with: CalendarDaysUseCase.init, scope: .singleton)
        DIContainer.shared.register(HabitHistoryUseCaseProtocol.self, with: HabitHistoryUseCase.init, scope: .singleton)
    }
    
    private func _registerConfiguration(in container: DIContainer) {
        let enabledFeatures: Set<AppFeatures>
        #if !DEBUG
        enabledFeatures = []
        #else
        enabledFeatures = []
        #endif
        
        let configuration = AppConfiguration(enabledFeatures: enabledFeatures)
        container.register(AppConfigurationProtocol.self, as: configuration, scope: .singleton)
    }
}
