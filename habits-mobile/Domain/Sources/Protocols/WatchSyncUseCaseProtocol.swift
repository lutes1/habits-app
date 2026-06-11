//
//  WatchSyncUseCaseProtocol.swift
//  Domain
//

import Combine

@MainActor
public protocol WatchSyncUseCaseProtocol: AnyObject {
    
    var dataUpdatedPublisher: AnyPublisher<Void, Never> { get }
    
    func setupWatchConnectivity()
    func syncCompletionToPhone(completion: HabitCompletion)
    func isLoggedIn() async -> Bool
}
