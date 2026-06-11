//
//  PlainTheme.swift
//  Habits
//
//  Created by Petru Lutenco on 12/6/25.
//

import SwiftUI

public struct PlainTheme: Theme {
    
    public init() { }
    
    public var title: String = "Plain"
    
    public var fontFamily: String = "Trebuchet MS"
    
    public let colorPalette: ColorPalette = .init(
        backgroundLight: Color(red: 0.925, green: 0.941, blue: 0.953),
        backgroundDark: Color(red: 0.058, green: 0.062, blue: 0.078),
        slectedCardBackgroundLight: Color(red: 0.86, green: 0.876, blue: 0.898),
        selectedCardBackgroundDark: Color(red: 0.018, green: 0.022, blue: 0.038),
        lightShadowDark: Color(red: 0.073, green: 0.077, blue: 0.105),
        lightShadowLight: .white,
        darkShadowDark: .black,
        darkShadowLight: Color(red: 0.820, green: 0.851, blue: 0.902),
        checkboxAccentLight: Color(red: 0.058, green: 0.062, blue: 0.078), // backgroundDark
        checkboxAccentDark: Color(red: 0.925, green: 0.941, blue: 0.953), // backgroundLight
        checkboxSecondaryLight: Color(red: 0.925, green: 0.941, blue: 0.953), // backgroundLight
        checkboxSecondaryDark: Color(red: 0.058, green: 0.062, blue: 0.078), // backgroundDark
        nestedCardUnselectedBackgroundLight: Color(red: 0.86, green: 0.876, blue: 0.898),
        nestedCardUnselectedBackgroundDark: Color(red: 0.068, green: 0.072, blue: 0.088),
        nestedCardSelectedBackgroundLight: Color(red: 0.8, green: 0.816, blue: 0.828),
        nestedCardSelectedBackgroundDark: Color(red: 0.018, green: 0.022, blue: 0.038)
    )
}
