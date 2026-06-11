//
//  AppUpdateUseCase.swift
//
//
//  Created by Petru Lutenco on 27.03.2024.
//

import Foundation
import Shared

public protocol AppUpdateUseCaseProtocol: Actor {
    func hasAppUpdate() async -> (hasUpdate: Bool, isForceUpdate: Bool)
}

actor AppUpdateUseCase: AppUpdateUseCaseProtocol {
    
    private let _appVersionRepository: AppUpdateRepositoryProtocol
    private let _analyticsService: AnalyticsServiceProtocol
    
    init(
        appVersionRepository: AppUpdateRepositoryProtocol,
        analyticsService: AnalyticsServiceProtocol
    ) {
        _appVersionRepository = appVersionRepository
        _analyticsService = analyticsService
    }
    
    func hasAppUpdate() async -> (hasUpdate: Bool, isForceUpdate: Bool) {
        do {
            let appUpdate = try await _appVersionRepository.checkAppVersion()
            
            guard appUpdate.hasNewVersion else {
                return (false, false)
            }
            
            guard !appUpdate.wasUpdatePresentedForTheCurrentVersion || appUpdate.shouldForceUpdate else {
                return (false, false)
            }
            
            return (true, appUpdate.shouldForceUpdate)
        } catch {
            await _analyticsService.track(error, message: "An error occurred while checking for a new app version")
            return (false, false)
        }
    }
}
