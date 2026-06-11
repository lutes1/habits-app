//
//  HabitCompletionIndicatorView.swift
//  Habits
//
//  Created by Petru Lutenco on 4/25/25.
//

import SwiftUI

public struct CompletionIndicatorView: View {
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.theme) var theme
    let toggled: Bool
    let size: CGFloat
    
    var indicatorSize: CGFloat {
        size * 0.4
    }
    
    var borderSize: CGFloat {
        size * 0.1
    }
    
    var accentColor: Color {
        colorScheme == .light ? theme.colorPalette.checkboxAccentLight : theme.colorPalette.checkboxAccentDark
    }
    
    var secondaryColor: Color {
        colorScheme == .light ? theme.colorPalette.checkboxSecondaryLight : theme.colorPalette.checkboxSecondaryDark
    }
    
    public init(toggled: Bool, size: CGFloat = 28) {
        self.toggled = toggled
        self.size = size
    }
    
    public var body: some View {
        Circle()
            .fill(toggled ? accentColor : .clear)
            .stroke(accentColor, lineWidth: 3)
            .overlay {
                if toggled {
                    Image(systemName: "checkmark")
                        .resizable()
                        .frame(width: indicatorSize, height: indicatorSize)
                        .foregroundStyle(secondaryColor)
                        .fontWeight(.bold)
                        .transition(.scale.combined(with: .blurReplace))
                }
            }
            .shadow(radius: toggled ? 8 : 0)
            .frame(width: size, height: size)
            .transition(.scale.combined(with: .opacity))
    }
}
