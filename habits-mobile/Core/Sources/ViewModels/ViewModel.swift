//
//  ViewModel.swift
//  
//
//  Created by Petru Lutenco on 30.01.2024.
//

import Foundation
import Shared
import Domain
import os

@MainActor
public protocol ViewModelProtocol {
    var pageState: PageState { get }

    func track(event: AnalyticsEvents)
    func hapticFeedback(_ style: HapticFeedback)
}

@MainActor
@Observable
class ViewModel: ViewModelProtocol {
    let analyticsService: AnalyticsServiceProtocol
    let toastProvider: ToastProviderProtocol
    let logger: AppLoggerProtocol

    var pageState: PageState = .ready

    init(
        analyticsService: AnalyticsServiceProtocol,
        toastProvider: ToastProviderProtocol,
        logger: AppLoggerProtocol
    ) {
        self.analyticsService = analyticsService
        self.toastProvider = toastProvider
        self.logger = logger
    }
    
    func track(event: AnalyticsEvents) {
        Task {
            await analyticsService.track(event: event)
        }
    }
    
    func onError(
        _ error: Error? = nil,
        message: String,
        properties: [String: String]? = nil,
        updatePageState: Bool = false,
        showToast: Bool = false,
        preventAnalyticsTacking: Bool = false
    ) {
        if let error {
            logger.error("\(message): \(error.localizedDescription)")
        } else {
            logger.error(message)
        }

        Task {
            if let error {
                if let properties {
                    await analyticsService.track(error: error, message: message, properties: properties)
                } else {
                    await analyticsService.track(error, message: message)
                }
            } else if !preventAnalyticsTacking {
                if let properties {
                    await analyticsService.track(errorMessage: message, properties: properties)
                } else {
                    await analyticsService.track(errorMessage: message)
                }
            }
        }

        if updatePageState {
            pageState = .error(message)
        }

        if showToast {
            toastProvider.showError(message: message)
        }
    }
    
    func hapticFeedback(_ style: HapticFeedback = .medium) {
        hapticBeep(style)
    }
}
