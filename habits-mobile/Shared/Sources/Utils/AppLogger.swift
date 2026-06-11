//
//  AppLogger.swift
//  Shared
//
//  Created by Petru Lutenco on 22.10.2025.
//

import Foundation
import os

final class AppLogger: @unchecked Sendable, AppLoggerProtocol {
    private let _logger: os.Logger

    private var _isDisabled: Bool = false

    func disable() {
        _isDisabled = true
    }
    
    init() {
        _logger = Logger(subsystem: Bundle.main.bundleIdentifier!, category: "HabitonApp")
    }
    
    func error(_ message: String) {
        guard !_isDisabled else { 
            return 
        }

        _logger.error("\(message, privacy: .public)")
    }
        
    func warning(_ message: String) {
        guard !_isDisabled else { 
            return 
        }

        _logger.warning("\(message, privacy: .public)")
    }
    
    func info(_ message: String) {
        guard !_isDisabled else { 
            return 
        }

        _logger.info("\(message, privacy: .public)")
    }
}

