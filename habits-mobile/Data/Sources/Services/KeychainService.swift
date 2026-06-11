//
//  KeychainService.swift
//  Data
//
//  Created by vadim josan on 07.11.2023.
//

import Foundation
import KeychainAccess
import Shared
import os

protocol KeychainServiceProtocol: Actor {
    func set(key: String, value: String?)
    func get(key: String) -> String?
    func remove(key: String) throws
    func clean()
}

actor KeychainService: KeychainServiceProtocol {
    private var _keychain: Keychain
    private var _logger: AppLoggerProtocol
    private var _anayticService: AnalyticsServiceProtocol
    
    init(
        keychain: Keychain,
        logger: AppLoggerProtocol,
        anayticService: AnalyticsServiceProtocol
    ) {
        _keychain = keychain
        _logger = logger
        _anayticService = anayticService
    }
    
    func set(key: String, value: String?) {
        _keychain[string: key] = value
    }

    func get(key: String) -> String? {
        _keychain[string: key]
    }
    
    func remove(key: String) throws {
        try _keychain.remove(key)
    }
    
    func clean() {
        do {
            // Preserve user ID before cleanup
            let userId = _keychain[string: StorageKeys.userId]
            
            try _keychain.removeAll()
            
            // Restore user ID after cleanup
            if let userId = userId {
                _keychain[string: StorageKeys.userId] = userId
            }
            
            _logger.info("Keychain cleaned up after a fresh install")
        } catch {
            Task {
                await _anayticService.track(error: error)
            }
        }
    }
}
