//
//  ColorPalette.swift
//  Habits
//
//  Created by Petru Lutenco on 12/6/25.
//

import SwiftUI

public struct ColorPalette: Sendable {
    public let backgroundLight: Color
    public let backgroundDark: Color
    public let selectedCardBackgroundLight: Color
    public let selectedCardBackgroundDark: Color
    public let unselectedCardBackgroundLight: Color
    public let unselectedCardBackgroundDark: Color
    public let lightShadowDark: Color
    public let lightShadowLight: Color
    public let darkShadowDark: Color
    public let darkShadowLight: Color
    public let checkboxAccentLight: Color
    public let checkboxAccentDark: Color
    public let checkboxSecondaryLight: Color
    public let checkboxSecondaryDark: Color
    public let nestedCardUnselectedBackgroundLight: Color
    public let nestedCardUnselectedBackgroundDark: Color
    public let nestedCardSelectedBackgroundLight: Color
    public let nestedCardSelectedBackgroundDark: Color
    
    public init(
        backgroundLight: Color,
        backgroundDark: Color,
        slectedCardBackgroundLight: Color,
        selectedCardBackgroundDark: Color,
        lightShadowDark: Color,
        lightShadowLight: Color,
        darkShadowDark: Color,
        darkShadowLight: Color,
        checkboxAccentLight: Color,
        checkboxAccentDark: Color,
        checkboxSecondaryLight: Color,
        checkboxSecondaryDark: Color,
        nestedCardUnselectedBackgroundLight: Color,
        nestedCardUnselectedBackgroundDark: Color,
        nestedCardSelectedBackgroundLight: Color,
        nestedCardSelectedBackgroundDark: Color
    ) {
        self.backgroundLight = backgroundLight
        self.backgroundDark = backgroundDark
        self.selectedCardBackgroundLight = slectedCardBackgroundLight
        self.selectedCardBackgroundDark = selectedCardBackgroundDark
        self.unselectedCardBackgroundLight = backgroundLight
        self.unselectedCardBackgroundDark = backgroundDark
        self.lightShadowDark = lightShadowDark
        self.lightShadowLight = lightShadowLight
        self.darkShadowDark = darkShadowDark
        self.darkShadowLight = darkShadowLight
        self.checkboxAccentLight = checkboxAccentLight
        self.checkboxAccentDark = checkboxAccentDark
        self.checkboxSecondaryLight = checkboxSecondaryLight
        self.checkboxSecondaryDark = checkboxSecondaryDark
        self.nestedCardUnselectedBackgroundLight = nestedCardUnselectedBackgroundLight
        self.nestedCardUnselectedBackgroundDark = nestedCardUnselectedBackgroundDark
        self.nestedCardSelectedBackgroundLight = nestedCardSelectedBackgroundLight
        self.nestedCardSelectedBackgroundDark = nestedCardSelectedBackgroundDark
    }
}
