//
//  ThemeEnvironmentKey.swift
//  Habits
//
//  Created by Petru Lutenco on 12/6/25.
//

import SwiftUI

public struct ThemeEnvironmentKey: EnvironmentKey {
    public static let defaultValue: Theme = PlainTheme()
}

public extension EnvironmentValues {
    var theme: Theme {
        get { self[ThemeEnvironmentKey.self] }
        set { self[ThemeEnvironmentKey.self] = newValue }
    }
}
