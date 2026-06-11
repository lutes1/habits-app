//
//  SyncRepositoryProtocol.swift
//  Domain
//
//  Created by Claude Code on 19.11.2025.
//

import Foundation

public protocol SyncRepositoryProtocol: Sendable {
    /// Perform full sync: push local changes and pull server changes
    func performFullSync() async throws

    /// Trigger a push of local changes to server (debounced)
    /// Used after local modifications
    func triggerLocalChangesPushSync() async
    
    /// Trigger a push of local changes immediately (bypassing debounce)
    func triggerImmediatePushSync() async

    /// Pull changes from server
    func pullServerChanges() async throws
}
