//
//  HapticFeedback.swift
//  Shared
//
//  Created by Petru Lutenco on 5/14/25.
//

import Foundation
#if os(iOS)
import UIKit
#endif

public enum HapticFeedback {
    case light
    case medium
    case heavy
    case soft
    case rigid
}

#if os(iOS)
extension HapticFeedback {
    var uiFeedbackStyle: UIImpactFeedbackGenerator.FeedbackStyle {
        switch self {
        case .light:
            return .light
        case .medium:
            return .medium
        case .heavy:
            return .heavy
        case .soft:
            return .soft
        case .rigid:
            return .rigid
        }
    }
}
#endif
