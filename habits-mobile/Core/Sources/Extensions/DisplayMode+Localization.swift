//
//  DisplayMode+Localization.swift
//  Core
//
//  Created by Agent on 06.12.2025.
//

import Domain

public extension DisplayMode {
    var localizedTitle: String {
        switch self {
        case .yesterday: return LocalizedConstants.yesterday
        case .today: return LocalizedConstants.today
        }
    }
}
