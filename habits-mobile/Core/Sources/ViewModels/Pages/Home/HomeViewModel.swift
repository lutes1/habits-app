//
//  HomeViewModel.swift
//  Core
//
//  Created by Codex on 03.12.2025.
//

import Foundation
import Shared

@MainActor
public protocol HomePageActionsProtocol {
    func showHomePage(_ page: HomePages)
    func dismissHomePage()
}

@MainActor
public protocol HomeViewModelProtocol: ViewModelProtocol {
    var pages: [HomePages] { get }
    func initialize(actions: HomePageActionsProtocol)
    func open(_ page: HomePages)
    func dismiss()
}

@MainActor
@Observable
final class HomeViewModel: ViewModel, HomeViewModelProtocol {
    private var _actions: HomePageActionsProtocol?
    
    var pages: [HomePages] {
        HomePages.allCases
    }
    
    func initialize(actions: HomePageActionsProtocol) {
        _actions = actions
    }
    
    func open(_ page: HomePages) {
        _actions?.showHomePage(page)
    }
    
    func dismiss() {
        _actions?.dismissHomePage()
    }
}
