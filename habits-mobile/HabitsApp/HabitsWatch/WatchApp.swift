//
//  WatchApp.swift
//  WatchApp
//

import SwiftUI
import Shared
import Data
import Domain

import Core

@main
struct HabitsWatchApp: App {
    @State var viewModel: (any WatchHabitsViewModelProtocol)? = nil
    
    var body: some Scene {
        WindowGroup {
            ZStack {
                if let viewModel {
                    WatchHabitsView(viewModel: viewModel)
                } else {
                    ProgressView()
                }
            }
            .task {
                await WatchAppSetup.setup()
                let container = DIContainer.shared
                viewModel = container.resolve(WatchHabitsViewModelProtocol.self)
            }
        }
    }
}
