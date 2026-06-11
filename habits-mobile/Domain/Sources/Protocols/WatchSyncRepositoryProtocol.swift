//
//  WatchSyncRepositoryProtocol.swift
//  Data
//

import Foundation
import Combine

/// Callback invoked when data is received from phone
public typealias WatchDataReceivedCallback = () -> Void

/// Repository protocol for watch-side phone synchronization
/// Handles receiving data from phone and sending updates to phone
@MainActor
public protocol WatchSyncRepositoryProtocol: AnyObject {
    
    /// Publisher for data updates from phone
    var dataUpdatedPublisher: AnyPublisher<Void, Never> { get }
    
    /// Activate the watch connectivity session and set up message handling
    func activate()
    
    /// Send a completion update to the phone
    /// - Parameter completion: The completion to send to phone
    func syncCompletionToPhone(_ completion: HabitCompletion)
    
    /// Handle a message received from the phone
    /// - Parameter message: Raw message dictionary from WatchConnectivity
    func handleMessage(_ message: [String: Any]) async
}
