//
//  HabitsApi.swift
//  Data
//
//  Created by Claude Code on 19.11.2025.
//

import Foundation
import Papyrus

@API()
@Authorization(.bearer)
protocol HabitsApiProtocol {

    /// Pull sync: Fetch entities modified since the given timestamp
    /// - Parameters:
    ///   - request: Request body containing local versions of today's entities
    @POST("/sync/pull")
    func pullSync(
        request: Body<SyncPullRequest>
    ) async throws -> SyncPullResponse

    /// Push sync: Send local changes to server
    @POST("/sync/push")
    func pushSync(
        request: Body<SyncPushRequest>
    ) async throws -> SyncPushResponse
}
