//
//  AppViewModel.swift
//  Core
//
//  Created by vadim josan on 02.04.2025.
//

import Domain

@MainActor
public protocol AppViewModelAction {
    func presentAppUpdate(isForce: Bool)
}

@MainActor
public protocol AppViewModelProtocol {
    func checkAppUpdate() async
    func initialize(_ actions: AppViewModelAction)
}

@MainActor
class AppViewModel: AppViewModelProtocol {
    private let _appVersionUseCases: AppUpdateUseCaseProtocol
    private var _actions: AppViewModelAction!
    
    init(appVersionUseCases: AppUpdateUseCaseProtocol) {
        _appVersionUseCases = appVersionUseCases
    }
    
    func initialize(_ actions: AppViewModelAction) {
        _actions = actions
    }
    
    func checkAppUpdate() async {
        let (hasUpdate, isForceUpdate) = await _appVersionUseCases.hasAppUpdate()
        
        guard hasUpdate else {
            return
        }
        
        _actions.presentAppUpdate(isForce: isForceUpdate)
    }
}
