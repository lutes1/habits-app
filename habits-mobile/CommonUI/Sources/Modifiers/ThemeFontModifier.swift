//
//  ThemeFontModifier.swift
//  CommonUI
//
//  Created by Petru Lutenco on 12/21/25.
//

import SwiftUI

struct ThemeFontModifier: ViewModifier {

    @Environment(\.theme) private var theme: Theme

    private let _size: CGFloat
    
    init(size: CGFloat) {
        _size = size
    }
    
    func body(content: Content) -> some View {
        content
            .font(.custom(theme.fontFamily, size: _size))
    }
}
