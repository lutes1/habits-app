//
//  HomeSettingsViewModel.swift
//  Core
//
//  Created by Codex on 03.12.2025.
//

import Foundation

@MainActor
public protocol HomeSettingsViewModelProtocol: ViewModelProtocol {
    func initialize(actions: HomeSubpageActionsProtocol)
    func dismiss()
}

@MainActor
@Observable
final class HomeSettingsViewModel: ViewModel, HomeSettingsViewModelProtocol {
    private var _actions: HomeSubpageActionsProtocol?
    
    func initialize(actions: HomeSubpageActionsProtocol) {
        _actions = actions
    }
    
    func dismiss() {
        _actions?.dismissHomeSubpage()
    }
}
