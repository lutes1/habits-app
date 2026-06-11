//
//  AppCoordinator.swift
//  Habits
//
//  Created by Petru Lutenco on 01.11.2023.
//

import Foundation
import UIKit
import Shared
import Core
import Domain
import SwiftUI
import os

@MainActor
class AppCoordinator: NSObject, ApplicationCoordinatorProtocol {
    private let _urlLauncher: UrlLauncherProviderProtocol
    private var _appViewModel: AppViewModelProtocol?
    private var _analyticsService: AnalyticsServiceProtocol?
    private var _rootNavigationController: NavigationController!
    private var _tabBarController: AppTabBarController?
    private let _homeFlowCoordinator = HomeFlowCoordinator()
    private let _tabBarSelection = TabBarSelectionModel()
    private var _habitsTabIdentifier: String = "habits"
    private var _challengesTabIdentifier: String = "challenges"
    
    private var _habitsPage: HabitsPage? {
        _tabBarController?.viewController(for: HabitsPage.self)?.rootView
    }

    private var _challengesPage: ChallengesPage? {
        _tabBarController?.viewController(for: ChallengesPage.self)?.rootView
    }
    

    init(
        urlLauncher: UrlLauncherProviderProtocol
    ) {
        _urlLauncher = urlLauncher
    }

    func presentLoginScreen() {
        // Add login screen
    }

    func start() -> NavigationController {
        _rootNavigationController = NavigationController()
        _rootNavigationController.isNavigationBarHidden = true
        _homeFlowCoordinator.configure(navigationController: _rootNavigationController)
        _analyticsService = DIContainer.shared.resolve(AnalyticsServiceProtocol.self)
        _appViewModel = DIContainer.shared.resolve(AppViewModelProtocol.self)
        _appViewModel?.initialize(self)
        let tabBarController = _setupNativeTabBarController()
        
        if #available(iOS 26.0, *), UIDevice.current.userInterfaceIdiom == .phone {
            _rootNavigationController.setViewControllers([tabBarController], animated: false)
        } else {
            if #available(iOS 18.0, *) {
                tabBarController.isTabBarHidden = true
            } else {
                tabBarController.tabBar.isHidden = true
            }
            
            let rootHomeController = UIViewController()
            
            rootHomeController.addChild(tabBarController)
            rootHomeController.view.addSubview(tabBarController.view)
            tabBarController.didMove(toParent: rootHomeController)
            
            NSLayoutConstraint.activate([
                tabBarController.view.topAnchor.constraint(equalTo: rootHomeController.view.topAnchor),
                tabBarController.view.bottomAnchor.constraint(equalTo: rootHomeController.view.bottomAnchor),
                tabBarController.view.leadingAnchor.constraint(equalTo: rootHomeController.view.leadingAnchor),
                tabBarController.view.trailingAnchor.constraint(equalTo: rootHomeController.view.trailingAnchor),
            ])
            
            _setupCustomTabBar(in: rootHomeController, tabBarController: tabBarController)
            
            _rootNavigationController.setViewControllers([rootHomeController], animated: false)
        }

        return _rootNavigationController
    }

    func checkAppUpdate() async {
        await _appViewModel?.checkAppUpdate()
    }

    private func _setupNativeTabBarController() -> UITabBarController {
        let tabBarController = AppTabBarController()
        
        let habitsViewController = _createHabitsViewController()
        let habitsTab = UITab(
            title: LocalizedConstants.habitsTab,
            image: UIImage(systemName: "checkmark.circle")?.withRenderingMode(.alwaysOriginal),
            identifier: _habitsTabIdentifier,
            viewControllerProvider: { _ in habitsViewController }
        )
        
        let challengesViewController = _createChallengesViewController()
        let challengesTab = UITab(
            title: LocalizedConstants.challengesTab,
            image: UIImage(systemName: "flag")?.withRenderingMode(.alwaysOriginal),
            identifier: _challengesTabIdentifier,
            viewControllerProvider: { _ in challengesViewController }
        )
        
        let addNewTab = UISearchTab(
            title: LocalizedConstants.newTab,
            image: UIImage(systemName: "plus"),
            identifier: "Add",
            viewControllerProvider: { _ in UIViewController() }
        )
        
        tabBarController.delegate = self
        tabBarController.setTabs([habitsTab, challengesTab, addNewTab], animated: false)
        
        _tabBarController = tabBarController
        
        return tabBarController
    }
    
    private func _setupCustomTabBar(in rootHomeController: UIViewController, tabBarController: UITabBarController) {
        let customTabBarView = LiquidGlassUnavailableTabBarView(
            selection: _tabBarSelection,
            onAddButtonTapped: _handleCustomTabBarAddButton,
            onTabChanged: { tab in
                tabBarController.selectedIndex = tab.index
            }
        )
        
        let hostingController = UIHostingController(rootView: customTabBarView)
        hostingController.safeAreaRegions = .init()
        let view = hostingController.view!
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = .clear
        rootHomeController.view.addSubview(view)
        NSLayoutConstraint.activate([
            view.bottomAnchor.constraint(equalTo: rootHomeController.view.bottomAnchor),
            view.leadingAnchor.constraint(equalTo: rootHomeController.view.leadingAnchor),
            view.trailingAnchor.constraint(equalTo: rootHomeController.view.trailingAnchor)
        ])
    }
    
    func _handleCustomTabBarAddButton() {
        guard let _tabBarController else {
            return
        }
        
        if let selectedTab = _tabBarController.selectedTab {
            if selectedTab.identifier == _habitsTabIdentifier {
                presentAddNewHabit()
            } else if selectedTab.identifier == _challengesTabIdentifier {
                presentAddNewChallenge()
            }
        }
    }
    
    private func _createHabitsViewController() -> UIViewController {
        let habitsViewModel = DIContainer.shared.resolve(HabitsViewModelProtocol.self)
        habitsViewModel.initialize(actions: self, commitmentsActions: self)

        let habitsViewController = GenericSUIViewController(
            rootView: HabitsPage(viewModel: habitsViewModel)
        )
        habitsViewController.setSafeAreaRegions(.container)

        return habitsViewController
    }

    private func _createChallengesViewController() -> UIViewController {
        let challengesViewModel = DIContainer.shared.resolve(ChallengesViewModelProtocol.self)
        challengesViewModel.initialize(actions: self, commitmentsActions: self)

        let challengesViewController = GenericSUIViewController(
            rootView: ChallengesPage(viewModel: challengesViewModel)
        )
        challengesViewController.setSafeAreaRegions(.container)

        return challengesViewController
    }
    
    private func _showUpdateDialogue(model: AppUpdateDialogModel) {
        let view = AppUpdateDialog(model: model) { [weak self] in
            guard let self else { return }
            _rootNavigationController.dismiss(animated: true)
        }

        let vc = UIHostingController.init(rootView: view)
        vc.view.backgroundColor = .clear
        vc.modalPresentationStyle = .overFullScreen
        vc.modalTransitionStyle = .crossDissolve

        _rootNavigationController.present(vc, animated: true)
    }

    private func _onUpdateDialogConfirmed(isForceUpdate: Bool) async {
        await _showAppInAppStore()

        if isForceUpdate {
            await _analyticsService?.track(event: .forceUpdateSelected)
        } else {
            await _analyticsService?.track(event: .softUpdateSelected)
        }
    }

    private func _onSkipUpdateDialog(isForceUpdate: Bool) async {
        if isForceUpdate {
            await _analyticsService?.track(errorMessage: "[UPDATE SKIPPED] - User should never be able to skip a force update.")
        } else {
            await _analyticsService?.track(event: .softUpdateSkipped)
        }
    }

    private func _showAppInAppStore() async {
        do {
            try _urlLauncher.showAppInAppStore()
        } catch {
            await _analyticsService?.track(error, message: "Unable to open App Store link")
        }
    }
}

extension AppCoordinator: CommitmentsPageActionsProtocol {
    func onDisplayModeChanged(_ mode: DisplayMode) {
        _habitsPage?.onDisplayModeChanged(mode)
        _challengesPage?.onDisplayModeChanged(mode)
    }
}

extension AppCoordinator: UITabBarControllerDelegate {
    func tabBarController(_ tabBarController: UITabBarController, shouldSelectTab tab: UITab) -> Bool {
        if tab is UISearchTab {
            _handleCustomTabBarAddButton()
            return false
        }
        return true
    }
}

extension AppCoordinator: HabitsPageActionsProtocol {
    func presentAddNewHabit() {
        let newHabitViewModel = DIContainer.shared.resolve(NewHabitViewModelProtocol.self)
        newHabitViewModel.initialize(actions: self)

        let newHabitViewController = GenericSUIViewController(
            rootView: NewHabitPage(viewModel: newHabitViewModel)
        )
        newHabitViewController.setSafeAreaRegions(.container)

        hapticBeep()

        _rootNavigationController.present(newHabitViewController, animated: true)
    }

    func showHabitDetails(_ habit: Habit, forDate date: Date) {
        let habitDetailsViewModel = DIContainer.shared.resolve(HabitDetailsViewModelProtocol.self)
        habitDetailsViewModel.initialize(actions: self, habit: habit, forDate: date, isEditMode: false)

        let habitDetailsViewController = GenericSUIViewController(
            rootView: HabitDetailsPage(viewModel: habitDetailsViewModel)
        )
        habitDetailsViewController.setSafeAreaRegions(.container)

        hapticBeep()

        _rootNavigationController.pushViewController(habitDetailsViewController, animated: true)
    }
    
    func showHome() {
        _homeFlowCoordinator.showHome()
    }
}

extension AppCoordinator: AppViewModelAction {
    func presentAppUpdate(isForce: Bool) {
        let title = isForce
            ? "Update Required"
            : "Update Available"

        let message = isForce
            ? "We've launched a new and improved version of the app. Please update to continue using the app."
            : "We've launched a new and improved version of the app. Would you like to update it now?"

        let updateModel: AppUpdateDialogModel = .init(
            title: title,
            message: message,
            confirmAction: {
                Task { @MainActor [weak self] in guard let self else { return }
                    await _onUpdateDialogConfirmed(isForceUpdate: isForce)
                }
            }, skipAction: {
                Task { [weak self] in guard let self else { return }
                    await _onSkipUpdateDialog(isForceUpdate: isForce)
                }
            },
            isForceUpdate: isForce
        )

        _showUpdateDialogue(model: updateModel)
    }
}

extension AppCoordinator: NewHabitPageActionsProtocol {
    func onSaveNewHabit(_ habit: Habit) {
        hapticBeep()
        _habitsPage?.onNewHabitCreated(habit)
        _rootNavigationController.dismiss(animated: true)
    }
}

extension AppCoordinator: HabitDetailsPageActionsProtocol {
    func onDelete(_ habitId: UUID) {
        _habitsPage?.onHabitDeleted(habitId)
        _rootNavigationController.popViewController(animated: true)
    }

    func dismiss() {
        _rootNavigationController.popViewController(animated: true)
    }

    func reloadHabits() {
        _habitsPage?.reload()
    }
}

extension AppCoordinator: ChallengesPageActionsProtocol {
    func presentAddNewChallenge() {
        let newChallengeViewModel = DIContainer.shared.resolve(NewChallengeViewModelProtocol.self)
        newChallengeViewModel.initialize(actions: self)

        let newChallengeViewController = GenericSUIViewController(
            rootView: NewChallengePage(viewModel: newChallengeViewModel)
        )
        newChallengeViewController.setSafeAreaRegions(.container)

        hapticBeep()

        _rootNavigationController.present(newChallengeViewController, animated: true)
    }
    
    func showChallengeDetails(_ challenge: Challenge, referenceDate: Date) {
        let challengeDetailsViewModel = DIContainer.shared.resolve(ChallengeDetailsViewModelProtocol.self)
        challengeDetailsViewModel.initialize(actions: self, challenge: challenge, referenceDate: referenceDate)

        let challengeDetailsViewController = GenericSUIViewController(
            rootView: ChallengeDetailsPage(viewModel: challengeDetailsViewModel)
        )
        challengeDetailsViewController.setSafeAreaRegions(.container)

        hapticBeep()

        _rootNavigationController.pushViewController(challengeDetailsViewController, animated: true)
    }
}

extension AppCoordinator: NewChallengePageActionsProtocol {
    func onChallengeSaved(_ challenge: Challenge) {
        hapticBeep()
        if let originChallengeId = challenge.originChallengeId {
            _challengesPage?.onNewChallengeCreated(challenge)
            _challengesPage?.onChallengeArchived(originChallengeId)
            _rootNavigationController.popViewController(animated: false)
            _rootNavigationController.dismiss(animated: true)
            _challengesPage?.reload()
            return
        }

        _challengesPage?.onNewChallengeCreated(challenge)
        _rootNavigationController.dismiss(animated: true)
    }

    func onCancelled() {
        _rootNavigationController.dismiss(animated: true)
    }
}

// MARK: - Widget Deep Linking
extension AppCoordinator {
    /// Routes a deep link received from a widget tap to the matching tab/page.
    func handleDeepLink(_ link: WidgetDeepLink) {
        _resetToRoot()

        switch link {
        case .habitsList:
            _selectTab(.habits)
        case .challengesList:
            _selectTab(.challenges)
        case .habitDetails(let id):
            _selectTab(.habits)
            Task { [weak self] in await self?._openHabitDetails(id: id) }
        case .challengeDetails(let id):
            _selectTab(.challenges)
            Task { [weak self] in await self?._openChallengeDetails(id: id) }
        }
    }

    private func _selectTab(_ tab: AppTab) {
        switch tab {
        case .habits:
            _tabBarController?.selectTab(ofType: HabitsPage.self)
        case .challenges:
            _tabBarController?.selectTab(ofType: ChallengesPage.self)
        }
        // Keeps the custom tab bar (iOS < 26) selection in sync.
        _tabBarSelection.selectedTab = tab
    }

    private func _resetToRoot() {
        if _rootNavigationController.presentedViewController != nil {
            _rootNavigationController.dismiss(animated: false)
        }
        _rootNavigationController.popToRootViewController(animated: false)
    }

    private func _openHabitDetails(id: UUID) async {
        let habitsUseCase = DIContainer.shared.resolve(HabitsUseCasesProtocol.self)
        do {
            let habits = try await habitsUseCase.getHabits()
            if let habit = habits.first(where: { $0.id == id }) {
                showHabitDetails(habit, forDate: Date())
                return
            }

            let archivedHabits = try await habitsUseCase.getArchivedHabits()
            if let habit = archivedHabits.first(where: { $0.id == id }) {
                showHabitDetails(habit, forDate: Date())
            }
        } catch {
            await _analyticsService?.track(error, message: "Unable to open habit from widget deep link")
        }
    }

    private func _openChallengeDetails(id: UUID) async {
        let challengesUseCase = DIContainer.shared.resolve(ChallengesUseCaseProtocol.self)
        do {
            let challenges = try await challengesUseCase.getChallenges()
            if let challenge = challenges.first(where: { $0.id == id }) {
                showChallengeDetails(challenge, referenceDate: Date())
                return
            }

            let archivedChallenges = try await challengesUseCase.getArchivedChallenges()
            if let challenge = archivedChallenges.first(where: { $0.id == id }) {
                showChallengeDetails(challenge, referenceDate: Date())
            }
        } catch {
            await _analyticsService?.track(error, message: "Unable to open challenge from widget deep link")
        }
    }
}

extension AppCoordinator: ChallengeDetailsPageActionsProtocol {
    func reloadChallenges() {
        _challengesPage?.reload()
    }

    func presentContinueChallenge(_ challenge: Challenge) {
        let newChallengeViewModel = DIContainer.shared.resolve(NewChallengeViewModelProtocol.self)
        newChallengeViewModel.initialize(actions: self)
        newChallengeViewModel.configureForContinuation(from: challenge)

        let newChallengeViewController = GenericSUIViewController(
            rootView: NewChallengePage(viewModel: newChallengeViewModel)
        )
        newChallengeViewController.setSafeAreaRegions(.container)

        hapticBeep()

        _rootNavigationController.present(newChallengeViewController, animated: true)
    }
}
