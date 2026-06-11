//
//  HomePages.swift
//  Core
//
//  Created by Codex on 03.12.2025.
//

import Foundation

public enum HomePages: String, CaseIterable, Identifiable, Sendable {
    case settings
    case statistics
    case archived
    
    public var id: String { rawValue }
    
    public var title: String {
        switch self {
        case .settings:
            return LocalizedConstants.homeSettings
        case .statistics:
            return LocalizedConstants.homeStatistics
        case .archived:
            return LocalizedConstants.archiveTab
        }
    }
    
    public var subtitle: String? {
        switch self {
        case .settings:
            return LocalizedConstants.homeSettingsSubtitle
        case .statistics:
            return LocalizedConstants.homeStatisticsSubtitle
        case .archived:
            return LocalizedConstants.homeArchivedSubtitle
        }
    }
}
