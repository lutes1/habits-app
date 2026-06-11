//
//  WatchConnectivityServiceProtocol.swift
//  Domain
//

import Foundation
import Combine

public enum WatchSyncMessage: String {
    case habitsUpdated
    case completionToggled
    case displayModeChanged
    case requestFullSync
    case syncCompletions
    case syncComplete
    case habitDeleted
    case watchCompletionSync // Watch sends completion updates to iOS
}

public struct SyncResult {
    public let habitsCount: Int
    public let completionsCount: Int

    public init(habitsCount: Int, completionsCount: Int) {
        self.habitsCount = habitsCount
        self.completionsCount = completionsCount
    }
}

@MainActor
public protocol WatchConnectivityServiceProtocol: AnyObject {
    /// Publisher for watch completion updates (phone side)
    var watchCompletionPublisher: AnyPublisher<HabitCompletion, Never> { get }
    
    /// Publisher for generic messages (allows repositories to handle messages)
    var messagePublisher: AnyPublisher<[String: Any], Never> { get }
    
    /// Activate the watch connectivity session
    func activate()
    
    /// Send habits to watch
    /// - Parameter habits: Array of habits to sync
    func syncHabits(_ habits: [Habit])
    
    /// Send a single completion update to watch
    /// - Parameters:
    ///   - habitId: ID of the habit
    ///   - completionId: ID of the completion (nil if removing)
    ///   - date: Date of the completion
    func syncCompletion(habitId: UUID, completionId: UUID?, date: Date)
    
    /// Send a completion to watch
    /// - Parameter completion: The completion to sync
    func syncCompletion(_ completion: HabitCompletion)
    
    /// Send display mode change to watch
    /// - Parameter mode: Display mode as string
    func syncDisplayMode(_ mode: String)
    
    /// Request full sync from watch
    func requestFullSync()
    
    /// Send multiple completions to watch for a specific date
    /// - Parameters:
    ///   - completions: Array of completions to sync
    ///   - date: Target date
    ///   - displayMode: Optional display mode
    func syncCompletions(_ completions: [HabitCompletion], for date: Date, displayMode: String?)
    
    /// Send habit deletion to watch
    /// - Parameter habitId: ID of the habit to delete
    func deleteHabit(habitId: UUID)
    
    /// Send a generic message through the watch connectivity session
    /// - Parameter message: Dictionary containing the message data
    func sendMessage(_ message: [String: Any])
}
