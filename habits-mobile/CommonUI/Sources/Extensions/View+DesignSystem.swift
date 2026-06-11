//
//  View+.swift
//  Habits
//
//  Created by Petru Lutenco on 12/6/25.
//

import SwiftUI
#if !os(watchOS)
import VariableBlur
#endif

public extension View {
    func pageBackground() -> some View {
        self.background(PageBackgroundColor())
    }
    func cardBackground(isFocused: Bool = false) -> some View {
        self.modifier(CardBackgroundModifier(isFocused: isFocused))
    }

#if !os(watchOS)
    func variableBlurHeader() -> some View {
        self.background {
            VariableBlurView(maxBlurRadius: 20, direction: .blurredTopClearBottom)
                .ignoresSafeArea()
        }
    }
    
    func variableBlurFooter(height: CGFloat = 100) -> some View {
        self.overlay(alignment: .bottom) {
            VariableBlurView(maxBlurRadius: 20, direction: .blurredBottomClearTop)
                .frame(height: height)
                .ignoresSafeArea()
        }
    }
#endif
    
    func themeFont(size: CGFloat) -> some View {
        self.modifier(ThemeFontModifier(size: size))
    }
    
    func size(_ size: CGFloat) -> some View {
        self.frame(width: size, height: size)
    }
}
