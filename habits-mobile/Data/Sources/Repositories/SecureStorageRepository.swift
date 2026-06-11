//
//  SecureStorageRepository.swift
//  Data
//
//  Created by vadim josan on 06.11.2023.
//

import Foundation
import Domain
import Shared
import os

actor SecureStorageRepository: SecureStorageRepositoryProtocol {
    
    private let _keychainService: KeychainServiceProtocol
    
    private var _accessTokenCache: String?
    private var _expirationDateCache: Date?
    private let _logger: AppLoggerProtocol
    
    init(keychainService: KeychainServiceProtocol, logger: AppLoggerProtocol) {
        _keychainService = keychainService
        _logger = logger
    }
    
    func removeAccountData() throws {
        _logger.info("Removing account data")
    }
    
    func clean() async {
        _logger.info("Cleaning the keychain")
        await _keychainService.clean()
    }
    
    func getUserId() async -> String? {
        await _keychainService.get(key: StorageKeys.userId)
    }
    
    func setUserId(_ userId: String) async {
        _logger.info("Setting userId in keychain: \(userId)")
        await _keychainService.set(key: StorageKeys.userId, value: userId)
    }
}
