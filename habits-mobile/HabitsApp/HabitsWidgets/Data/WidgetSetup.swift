//
//  WidgetDataProvider.swift
//  Habits
//
//  Created by Petru Lutenco on 10/12/25.
//

import Data
import Foundation
import Domain
import Shared

class WidgetSetup {
    static func setup() async {
        let container = await  DIContainer.shared
        let registerers: [RegistererProtocol] = await [
            SharedSetup(),
            DomainSetup(),
            DataSetup()
        ]
        
        for registerer in registerers {
            await registerer.setupForWidgets(with: container)
        }
    }
}
