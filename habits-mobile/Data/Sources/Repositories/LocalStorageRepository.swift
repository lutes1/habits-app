//
//  UserDefaultsStorage.swift
//  Data
//
//  Created by vadim josan on 06.11.2023.
//

import Foundation
import Domain
import Shared

@MainActor
final class LocalStorageRepository: LocalStorageRepositoryProtocol {
    
    private var _userDefaults: UserDefaults
    
    init(userDefaults: UserDefaults) {
        _userDefaults = userDefaults
    }
    
    func getSelectedEnvironment() -> AppEnvironment? {
        let selectedEnvironmentRawValue = _userDefaults.integer(forKey: StorageKeys.Environment.selectedEnvironment)

        return AppEnvironment(rawValue: selectedEnvironmentRawValue)
    }
    
    func setSelectedEnvironment(_ env: AppEnvironment) {
        _userDefaults.setValue(env.rawValue, forKey: StorageKeys.Environment.selectedEnvironment)
    }

    func wasPreviouslyLaunched() -> Bool {
        _userDefaults.bool(forKey: StorageKeys.wasPreviouslyLaunched)
    }
    
    func setWasPreviouslyLaunched(_ value: Bool) {
        _userDefaults.setValue(value, forKey: StorageKeys.wasPreviouslyLaunched)
    }

    func getPresentedUpdateVersion() -> String? {
        _userDefaults.string(forKey: StorageKeys.presentedUpdateVersion)
    }

    func setPresentedUpdateVersion(_ value: String) {
        _userDefaults.setValue(value, forKey: StorageKeys.presentedUpdateVersion)
    }

    func getEarlyMorningDisplayMode() -> String? {
        _userDefaults.string(forKey: StorageKeys.earlyMorningDisplayMode)
    }

    func setEarlyMorningDisplayMode(_ mode: String) {
        _userDefaults.setValue(mode, forKey: StorageKeys.earlyMorningDisplayMode)
    }

    func set<T: Codable>(_ item: T, for key: String) throws {
        try _userDefaults.setCodable(item, forKey: key)
    }

    func get<T: Codable>(key: String) throws -> T {
        try _userDefaults.getCodable(forKey: key)
    }
}
