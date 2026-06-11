//
//  AppLoggerProtocol.swift
//  Domain
//
//  Created by Petru Lutenco on 22.10.2025.
//

import Foundation

public protocol AppLoggerProtocol: Sendable {
    func error(_ message: String)
    func warning(_ message: String)
    func info(_ message: String)
    
    // Can be used when testing, to silence a service
    func disable()
}
