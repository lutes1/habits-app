//
//  WatchAppSetup.swift
//  WatchApp
//

import Foundation
import Shared
import Data
import Domain

import Core

class WatchAppSetup {
    static func setup() async {
        let container = DIContainer.shared
        let registerers: [RegistererProtocol] = [
            SharedSetup(),
            DataSetup(),
            DomainSetup(),
            CoreSetup()
        ]

        for registerer in registerers {
            await registerer.setupForWatch(with: container)
        }
    }
}
