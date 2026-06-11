//
//  LocalStorageRepositoryProtocol.swift
//  Domain
//
//  Created by vadim josan on 06.11.2023.
//

import Foundation

@MainActor
public protocol LocalStorageRepositoryProtocol: Sendable, AnyObject {
    func getSelectedEnvironment() -> AppEnvironment?
    func setSelectedEnvironment(_ env: AppEnvironment)

    func wasPreviouslyLaunched() -> Bool
    func setWasPreviouslyLaunched(_ value: Bool)

    func getPresentedUpdateVersion() -> String?
    func setPresentedUpdateVersion(_ value: String)

    func getEarlyMorningDisplayMode() -> String?
    func setEarlyMorningDisplayMode(_ mode: String)

    func set<T: Codable>(_ item: T, for key: String) throws

    func get<T: Codable>(key: String) throws -> T
}
