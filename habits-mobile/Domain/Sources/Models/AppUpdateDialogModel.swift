//
//  AppUpdateDialogModel.swift
//  
//
//  Created by Petru Lutenco on 27.03.2024.
//

import Foundation

public struct AppUpdateDialogModel {
    public init(
        title: String,
        message: String,
        confirmAction: @escaping () -> Void,
        skipAction: @escaping () -> Void,
        isForceUpdate: Bool
    ) {
        self.title = title
        self.message = message
        self.confirmAction = confirmAction
        self.skipAction = skipAction
        self.isForceUpdate = isForceUpdate
    }
    
    public let title: String
    public let message: String
    public let confirmAction: () -> Void
    public let skipAction: () -> Void
    public let isForceUpdate: Bool
}
