//
//  CardBackgroundModifier.swift
//  Habits
//
//  Created by Petru Lutenco on 12/6/25.
//

import SwiftUI
#if !os(watchOS)
import Neumorphic
#endif

struct CardBackgroundModifier: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.theme) private var _theme: Theme

    let isFocused: Bool

    init(isFocused: Bool) {
        self.isFocused = isFocused
    }
    
    var focusedBackgroundColor: Color {
        colorScheme == .light ? _theme.colorPalette.selectedCardBackgroundLight : _theme.colorPalette.selectedCardBackgroundDark
    }
    
    var unfocusedBackgroundColor: Color {
        colorScheme == .light ? _theme.colorPalette.unselectedCardBackgroundLight : _theme.colorPalette.unselectedCardBackgroundDark
    }
    
    var lighterShadowColor: Color {
        colorScheme == .light ? _theme.colorPalette.lightShadowLight : _theme.colorPalette.lightShadowDark
    }
    
    var darkerShadowColor: Color {
        colorScheme == .light ? _theme.colorPalette.darkShadowLight : _theme.colorPalette.darkShadowDark
    }
    
    func body(content: Content) -> some View {
        content
            .background {
                RoundedRectangle(cornerRadius: 16)
                    .fill(isFocused ? focusedBackgroundColor : unfocusedBackgroundColor)
#if !os(watchOS)
                    .softOuterShadow(darkShadow: darkerShadowColor, lightShadow: lighterShadowColor, radius: 10)
#endif
        }
    }
}
