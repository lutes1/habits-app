//
//  Theme.swift
//  Habits
//
//  Created by Petru Lutenco on 12/6/25.
//

import Foundation

public protocol Theme: Sendable {
    var title: String { get }
    var fontFamily: String { get }
    var colorPalette: ColorPalette { get }
}
