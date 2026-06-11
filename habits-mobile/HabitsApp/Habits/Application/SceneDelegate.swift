//
// SceneDelegate.swift
// Habits
//
//  Created by Petru Lutenco on 30.10.2023.
//

import UIKit
import Core
import Domain
import Data
import Shared

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?
    private var _appCoordinator: AppCoordinator!
    private var _wasAppVersionChecked: Bool = false
    private var _wasAppInitialized = false
    private var _serverSyncUseCase: ServerSyncUseCaseProtocol?
    private var _appConfiguration: AppConfigurationProtocol?
    private var _pendingDeepLink: WidgetDeepLink?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = (scene as? UIWindowScene) else { return }

        window = UIWindow(windowScene: windowScene)

        // Show launch screen while setting up
        let launchStoryboard = UIStoryboard(name: "LaunchScreen", bundle: nil)
        let launchViewController = launchStoryboard.instantiateInitialViewController()
        window?.rootViewController = launchViewController
        window?.makeKeyAndVisible()

        // Capture a widget deep link from a cold launch; handled once setup completes.
        _pendingDeepLink = _deepLink(from: connectionOptions.urlContexts)

        sceneDidBecomeActive(scene)

        Task { @MainActor in
            await AppSetup.setup()
            _appConfiguration = DIContainer.shared.resolve(AppConfigurationProtocol.self)

            _wasAppInitialized = true
            let rootViewController = _initialiseRootController()
            window?.rootViewController = rootViewController

            if _appConfiguration?.isEnabled(.remoteSync) == true {
                await _serverSyncUseCase?.triggerLocalChangesPushSync()
            }

            _processPendingDeepLink()
        }
    }

    func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
        guard let deepLink = _deepLink(from: URLContexts) else { return }

        if _wasAppInitialized {
            _appCoordinator.handleDeepLink(deepLink)
        } else {
            _pendingDeepLink = deepLink
        }
    }

    private func _deepLink(from contexts: Set<UIOpenURLContext>) -> WidgetDeepLink? {
        contexts.lazy.compactMap { WidgetDeepLink(url: $0.url) }.first
    }

    private func _processPendingDeepLink() {
        guard let deepLink = _pendingDeepLink else { return }
        _pendingDeepLink = nil
        _appCoordinator.handleDeepLink(deepLink)
    }
    
    private func _initialiseRootController() -> UIViewController {
        _appCoordinator = DIContainer.shared.resolve(AppCoordinator.self)
        _serverSyncUseCase = DIContainer.shared.resolve(ServerSyncUseCaseProtocol.self)
        return _appCoordinator.start()
    }
    
    func sceneDidBecomeActive(_ scene: UIScene) {
        guard _wasAppInitialized else {
            return
        }

        Task {
            if _appConfiguration?.isEnabled(.remoteSync) == true {
                await _serverSyncUseCase?.sync()
            }
        }

#if !DEBUG
        guard !_wasAppVersionChecked else {
            // Start sync process when app becomes active again
            return
        }

        Task {
            await _appCoordinator.checkAppUpdate()
        }

        _wasAppVersionChecked = true
#endif
    }

    func sceneWillResignActive(_ scene: UIScene) {
        // No action needed - periodic sync has been removed
    }

    func sceneDidEnterBackground(_ scene: UIScene) {
        // No action needed - periodic sync has been removed
    }

    func sceneWillEnterForeground(_ scene: UIScene) {
        // Sync will be started when sceneDidBecomeActive is called
    }
}
