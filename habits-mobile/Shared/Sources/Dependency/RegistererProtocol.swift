//
//  Registerer.swift
//  Shared
//
//  Created by Petru Lutenco on 31.10.2023.
//

import Foundation

@MainActor
public protocol RegistererProtocol {
    func setup(with container: DIContainer) async
    func setupForWidgets(with container: DIContainer) async
    func setupForWatch(with container: DIContainer) async
}

public extension RegistererProtocol {
    func setupForWidgets(with container: DIContainer) async {
        await setup(with: container)
    }
    
    func setupForWatch(with container: DIContainer) async {
        await setup(with: container)
    }
}
