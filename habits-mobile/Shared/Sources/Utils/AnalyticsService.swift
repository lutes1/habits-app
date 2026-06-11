//
//  Logger.swift
//  Shared
//
//  Created by Petru Lutenco on 12.11.2023.
//

import Foundation

public protocol AnalyticsServiceProtocol: Actor {
    func track(event: AnalyticsEvents)
    func track(event: AnalyticsEvents, properties: [String: String])

    func track(error: Error)
    func track(_ error: Error, message: String)
    func track(error: Error, properties: [String: String])
    func track(error: Error, message: String, properties: [String: String])
    
    func track(errorMessage: String)
    func track(errorMessage: String, properties: [String: String])
}

// TODO: Implement with analytics provider
final actor AnalyticsService: AnalyticsServiceProtocol {
    private let _logger: AppLoggerProtocol
    
    init(logger: AppLoggerProtocol) {
        _logger = logger
    }
    
    func track(event: AnalyticsEvents) {
        // TODO: Integrate analytics service
    }
    
    func track(event: AnalyticsEvents, properties: [String: String]) {
        // TODO: Integrate analytics service
    }
    
    func track(error: Error) {
        // TODO: Integrate analytics service
        _logger.error("\(error)")
    }
    
    func track(_ error: Error, message: String) {
        // TODO: Integrate analytics service
        _logger.error("\(message)")
    }

    func track(error: Error, properties: [String: String]) {
        // TODO: Integrate analytics service
        _logger.error("\(error)")
    }
    
    func track(error: Error, message: String, properties: [String: String]) {
        // TODO: Integrate analytics service
        _logger.error("\(error)")
    }
    
    func track(errorMessage: String) {
        // TODO: Integrate analytics service
        _logger.error("\(errorMessage)")
    }
    
    func track(errorMessage: String, properties: [String: String]) {
        // TODO: Integrate analytics service
        _logger.error("\(errorMessage)")
    }
}
