//
//  CoreRegisterer.swift
//  Core
//
//  Created by Petru Lutenco on 31.10.2023.
//

import Foundation
import Shared
import PublicInitialiserMacro

@PublicInitialiser
public class CoreSetup: RegistererProtocol {
    public func setup(with container: DIContainer) {
        container.register(AppViewModelProtocol.self, with: AppViewModel.init)
        
        container.register(
            EnvironmentSettingsViewModelProtocol.self,
            with: EnvironmentSettingsViewModel.init
        )
        container.registerMock(
            EnvironmentSettingsViewModelProtocol.self,
            with: EnvironmentSettingsViewModelMock.init
        )
        
        container.register(HabitsViewModelProtocol.self, with: HabitsViewModel.init)
        container.register(NewHabitViewModelProtocol.self, with: NewHabitViewModel.init)
        container.register(HabitDetailsViewModelProtocol.self, with: HabitDetailsViewModel.init)
        container.register(ChallengesViewModelProtocol.self, with: ChallengesViewModel.init)
        container.register(NewChallengeViewModelProtocol.self, with: NewChallengeViewModel.init)
        container.register(ChallengeDetailsViewModelProtocol.self, with: ChallengeDetailsViewModel.init)
        container.register(HomeViewModelProtocol.self, with: HomeViewModel.init)
        container.register(HomeSettingsViewModelProtocol.self, with: HomeSettingsViewModel.init)
        container.register(HomeStatisticsViewModelProtocol.self, with: HomeStatisticsViewModel.init)
        container.register(HomeArchivedViewModelProtocol.self, with: HomeArchivedViewModel.init)
    }
    
    public func setupForWatch(with container: DIContainer) {
        // Register watch-specific ViewModels
        #if os(watchOS)
        container.register(WatchHabitsViewModelProtocol.self, with: WatchHabitsViewModel.init, scope: .singleton)
        #endif
    }
}
