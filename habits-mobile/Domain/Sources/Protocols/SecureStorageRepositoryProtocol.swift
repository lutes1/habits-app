//
//  SecureStorageRepositoryProtocol.swift
//  Domain
//
//  Created by vadim josan on 06.11.2023.
//

import Foundation

public protocol SecureStorageRepositoryProtocol: Actor {
    func clean() async
    func getUserId() async -> String?
    func setUserId(_ userId: String) async
}
