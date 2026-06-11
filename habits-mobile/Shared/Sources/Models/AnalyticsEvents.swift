//
//  AnalyticsEvents.swift
//  Shared
//
//  Created by Petru Lutenco on 15.11.2023.
//

import Foundation

public enum AnalyticsEvents: Sendable {
    // Onboarding
    case loggedIn(String)
    case loggedOut
    
    // App Update
    case presentingSoftUpdateDialog
    case presentingForceUpdateDialog
    case forceUpdateSelected
    case softUpdateSelected
    case softUpdateSkipped
    
    var name: String {
        switch self {
            // Onboarding
            case .loggedIn: "LoggedIn"
            case .loggedOut: "LoggedOut"
                
            // Update dialog
            case .presentingSoftUpdateDialog: "SoftUpdateDialogPresented"
            case .presentingForceUpdateDialog: "ForceUpdateDialogPresented"
            case .forceUpdateSelected: "ForceUpdateSelected"
            case .softUpdateSelected: "SoftUpdateSelected"
            case .softUpdateSkipped: "SoftUpdateSkipped"
        }
    }
}
