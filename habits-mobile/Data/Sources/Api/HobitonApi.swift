//
//  XAiApi.swift
//  Data
//
//  Created by Petru Lutenco on 3/26/25.
//

import Foundation
import Papyrus
import Domain

@API()
protocol CompletionApiProtocol {
    @GET("")
    func checkAppVersion(appVersion: Query<String>) async throws -> AppUpdateApiModel
}
