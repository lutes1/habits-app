//
//  HomeFlowCoordinator.swift
//  Habits
//
//  Created by Codex on 03.12.2025.
//

import SwiftUI
import Core
import Shared
import Domain

@MainActor
final class HomeFlowCoordinator {
    private weak var _navigationController: NavigationController?
    
    func configure(navigationController: NavigationController) {
        _navigationController = navigationController
    }
    
    func showHome() {
        let viewModel = DIContainer.shared.resolve(HomeViewModelProtocol.self)
        viewModel.initialize(actions: self)
        _push(HomePage(viewModel: viewModel))
    }
    
    private func _push<Page: View>(_ view: Page) {
        let viewController = GenericSUIViewController(rootView: view)
        viewController.setSafeAreaRegions(.container)
        _navigationController?.pushViewController(viewController, animated: true)
    }
    
    private func _showSettings() {
        let viewModel = DIContainer.shared.resolve(HomeSettingsViewModelProtocol.self)
        viewModel.initialize(actions: self)
        _push(HomeSettingsPage(viewModel: viewModel))
    }
    
    private func _showStatistics() {
        let viewModel = DIContainer.shared.resolve(HomeStatisticsViewModelProtocol.self)
        viewModel.initialize(actions: self)
        _push(HomeStatisticsPage(viewModel: viewModel))
    }
    
    private func _showArchived() {
        let viewModel = DIContainer.shared.resolve(HomeArchivedViewModelProtocol.self)
        viewModel.initialize(actions: self)
        _push(HomeArchivedPage(viewModel: viewModel))
    }
}

extension HomeFlowCoordinator: HomePageActionsProtocol {
    func showHomePage(_ page: HomePages) {
        switch page {
        case .settings:
            _showSettings()
        case .statistics:
            _showStatistics()
        case .archived:
            _showArchived()
        }
    }
    
    func dismissHomePage() {
        _navigationController?.popViewController(animated: true)
    }
}

extension HomeFlowCoordinator: HomeSubpageActionsProtocol {
    func dismissHomeSubpage() {
        _navigationController?.popViewController(animated: true)
    }
}

extension HomeFlowCoordinator: HomeArchivedPageActionsProtocol {
    func showHabitDetails(_ habit: Habit, forDate date: Date) {
        let viewModel = DIContainer.shared.resolve(HabitDetailsViewModelProtocol.self)
        viewModel.initialize(actions: self, habit: habit, forDate: date, isEditMode: false)
        _push(HabitDetailsPage(viewModel: viewModel))
    }
    
    func showChallengeDetails(_ challenge: Challenge, referenceDate: Date) {
        let viewModel = DIContainer.shared.resolve(ChallengeDetailsViewModelProtocol.self)
        viewModel.initialize(actions: self, challenge: challenge, referenceDate: referenceDate)
        _push(ChallengeDetailsPage(viewModel: viewModel))
    }
}

extension HomeFlowCoordinator: HabitDetailsPageActionsProtocol {
    func dismiss() {
        _navigationController?.popViewController(animated: true)
    }
    
    func reloadHabits() { }
}

extension HomeFlowCoordinator: ChallengeDetailsPageActionsProtocol {
    func reloadChallenges() { }

    func presentContinueChallenge(_ challenge: Challenge) { }
}
