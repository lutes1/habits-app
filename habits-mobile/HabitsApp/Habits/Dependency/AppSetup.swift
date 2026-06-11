//
//  AppSetup.swift
// Habits
//
//  Created by vadim josan on 16.11.2023.
//

import Foundation
import Domain
import Shared
import Data
import Core
import UIKit

@MainActor
public class AppSetup {
    
    private static let _registerers: [RegistererProtocol] = [
        SharedSetup(),
        DataSetup(),
        DomainSetup(),
        CoreSetup()
    ]
    
    public static func setup() async {
        
        let container = DIContainer.shared
        _registerFirst(container: container)
        
        for registerer in _registerers {
            await registerer.setup(with: container)
        }
    }
    
    private static func _registerFirst(container: DIContainer) {
        container.register(
            ToastProviderProtocol.self,
            with: ToastProvider.init,
            scope: .singleton
        )

        container.register(
            UrlLauncherProviderProtocol.self,
            with: UrlLauncherProvider.init,
            scope: .singleton
        )
        
        let urlLauncher = container.resolve(UrlLauncherProviderProtocol.self)
        let appCoordinator = AppCoordinator.init(urlLauncher: urlLauncher)
        container.register(ApplicationCoordinatorProtocol.self, as: appCoordinator, scope: .singleton)
        container.register(AppCoordinator.self, as: appCoordinator, scope: .singleton)
        
        container.register(DialogServiceProtocol.self, with: DialogService.init, scope: .singleton)
    }
}
