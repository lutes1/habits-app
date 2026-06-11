//
//  SharedRegisterer.swift
//  Shared
//
//  Created by Petru Lutenco on 12.11.2023.
//

import Foundation
import PublicInitialiserMacro
import os
#if canImport(UIKit)
import UIKit
#endif

@PublicInitialiser
public class SharedSetup: RegistererProtocol {
    public func setup(with container: DIContainer) {
        container.register(AppLoggerProtocol.self, with: AppLogger.init, scope: .singleton)
        container.register(AnalyticsServiceProtocol.self, with: AnalyticsService.init, scope: .singleton)
    }
}

#if os(iOS)
    @MainActor
    public func hapticBeep(_ type: HapticFeedback = .medium) {
        let generator = UIImpactFeedbackGenerator(style: type.uiFeedbackStyle)
        generator.impactOccurred()
    }
#else
    @MainActor
    public func hapticBeep(_ type: HapticFeedback = .medium) { }
#endif
