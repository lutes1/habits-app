//
//  AppEnvironment.swift
//  Domain
//
//  Created by vadim josan on 23.11.2023.
//

import Foundation

public enum AppEnvironment: Int, CaseIterable, Sendable {
    case prod = 1
    case local
    
    public var baseUrl: String {
        switch self {
            case .prod:
                EnvironmentUrls.prod
            case .local:
                EnvironmentUrls.local
        }
    }
    
    public var name: String {
        switch self {
            case .prod:
                "Production"
            case .local:
                "Develop"
        }
    }
}
