//
//  StorageKeys.swift
//  Data
//
//  Created by Petru Lutenco on 20.11.2023.
//

import Foundation

class StorageKeys {
    static let wasPreviouslyLaunched = "wasPreviouslyLaunched"
    static let presentedUpdateVersion = "presentedUpdateVersion"
    static let earlyMorningDisplayMode = "earlyMorningDisplayMode"
    static let userId = "com.habiton.userId"
    static let legacyStoreMigrationCompleted = "legacyStoreMigrationCompleted"

    struct Environment {
        static let selectedEnvironment = "selectedEnvironment"
    }
}
