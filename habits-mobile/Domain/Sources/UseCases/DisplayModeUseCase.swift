//
//  DisplayModeUseCase.swift
//  Domain
//

import Foundation
import Shared
import PublicInitialiserMacro

@MainActor
public protocol DisplayModeUseCaseProtocol: AnyObject, Sendable {
    var displayMode: DisplayMode { get }
    var isEarlyMorning: Bool { get }
    
    func getTargetDate() -> Date
    func setDisplayMode(_ mode: DisplayMode)
}

@MainActor
public final class DisplayModeUseCase: DisplayModeUseCaseProtocol {
    private let localStorageRepository: LocalStorageRepositoryProtocol
    public init(localStorageRepository: LocalStorageRepositoryProtocol) {
        self.localStorageRepository = localStorageRepository
    }
    
    public var isEarlyMorning: Bool {
        let currentHour = Calendar.current.component(.hour, from: Date())
        return currentHour < 4
    }
    
    public var displayMode: DisplayMode {
        if isEarlyMorning {
            if let storedModeString = localStorageRepository.getEarlyMorningDisplayMode(),
               let storedMode = DisplayMode(rawValue: storedModeString) {
                return storedMode
            } else {
                return .yesterday
            }
        } else {
            return .today
        }
    }
    
    public func getTargetDate() -> Date {
        return dateForDisplayMode(displayMode)
    }

    public func setDisplayMode(_ mode: DisplayMode) {
        if isEarlyMorning {
            localStorageRepository.setEarlyMorningDisplayMode(mode.rawValue)
        }
    }
    
    private func dateForDisplayMode(_ mode: DisplayMode) -> Date {
        switch mode {
        case .yesterday:
            return Calendar.current.date(byAdding: .day, value: -1, to: Date())?.endTime ?? Date()
        case .today:
            return Date()
        }
    }
}

extension Date {
    fileprivate var endTime: Date {
        return Calendar.current.date(bySettingHour: 23, minute: 59, second: 59, of: self) ?? self
    }
}
