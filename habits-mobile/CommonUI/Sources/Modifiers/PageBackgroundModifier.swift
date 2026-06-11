//
//  PageBackgroundModifier.swift
//  Habits
//
//  Created by Petru Lutenco on 12/6/25.
//

import SwiftUI

struct PageBackgroundColor: ShapeStyle {
    public init() { }
    
    public func resolve(in environment: EnvironmentValues) -> some ShapeStyle {
        if environment.colorScheme == .light {
            environment.theme.colorPalette.backgroundLight
        } else {
            environment.theme.colorPalette.backgroundDark
        }
    }
}

struct TextPrimaryColor: ShapeStyle {
    public init() { }
    public func resolve(in environment: EnvironmentValues) -> some ShapeStyle {
        if environment.colorScheme == .light {
            environment.theme.colorPalette.checkboxAccentLight
        } else {
            environment.theme.colorPalette.checkboxAccentDark
        }
    }
}

public extension ShapeStyle where Self == Never {
    static var pageBackground: some ShapeStyle {
        PageBackgroundColor()
    }

    static var textPrimary: some ShapeStyle {
        TextPrimaryColor()
    }

    static var textSecondary: some ShapeStyle {
        .textPrimary.opacity(0.3)
    }
}
