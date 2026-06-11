//
//  PhoneSyncRepositoryProtocol.swift
//  Data
//

import Foundation
import Combine

/// Repository protocol for phone-side watch synchronization
/// Handles sending data from phone to watch and receiving updates from watch
@MainActor
public protocol PhoneSyncRepositoryProtocol: AnyObject {
    
    /// Publisher for completion updates received from the watch
    var watchCompletionPublisher: AnyPublisher<HabitCompletion, Never> { get }
    
    /// Activate the watch connectivity session
    func activate()
    
    /// Sync habits to the watch
    /// - Parameter habits: Array of habits to send to watch
    func syncHabits(_ habits: [Habit])
    
    /// Sync a single completion to the watch
    /// - Parameter completion: The completion to send to watch
    func syncCompletion(_ completion: HabitCompletion)
    
    /// Sync multiple completions for a specific date to the watch
    /// - Parameters:
    ///   - completions: Array of completions to send
    ///   - date: The target date for these completions
    ///   - displayMode: Optional display mode setting
    func syncCompletions(_ completions: [HabitCompletion], for date: Date, displayMode: String?)
    
    /// Notify watch that a habit was deleted
    /// - Parameter habitId: ID of the deleted habit
    func deleteHabit(habitId: UUID)
    
    /// Sync display mode to watch
    /// - Parameter mode: The display mode to sync
    func syncDisplayMode(_ mode: String)
    
    /// Request a full sync from watch
    func requestFullSync()
}
