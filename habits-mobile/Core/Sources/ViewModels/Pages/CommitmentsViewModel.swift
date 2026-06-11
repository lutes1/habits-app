//
//  CommitmentsViewModel.swift
//  Core
//
//  Created by Petru Lutenco on 04.12.2025.
//

import Foundation
import Domain
import Shared
import WidgetKit
import Combine

@MainActor
public protocol CommitmentsPageActionsProtocol {
    func onDisplayModeChanged(_ mode: DisplayMode)
}

@MainActor
public protocol CommitmentsViewModelProtocol: ViewModelProtocol {
    var displayMode: DisplayMode { get set }
    var isEarlyMorning: Bool { get }
    var isSyncing: Bool { get }
    var isRemoteSyncEnabled: Bool { get }
    
    func initializeCommitmentsActions(_ actions: CommitmentsPageActionsProtocol)
    func setupDisplayMode()
    func switchModeTo(_ displayMode: DisplayMode)
    func updateDisplayMode(_ mode: DisplayMode)
    func reload()
    func refresh() async
    func loadLocalData() async
}

@MainActor
@Observable
class CommitmentsViewModel: ViewModel {
    let displayModeUseCase: DisplayModeUseCaseProtocol
    let appConfiguration: AppConfigurationProtocol
    let serverSyncUseCase: ServerSyncUseCaseProtocol
    var commitmentsActions: CommitmentsPageActionsProtocol?
    
    var displayMode: DisplayMode = .today
    var isSyncing: Bool = false
    var targetDate: Date = Date()
    var cancellables = Set<AnyCancellable>()
    
    var isEarlyMorning: Bool {
        displayModeUseCase.isEarlyMorning
    }
    
    var isRemoteSyncEnabled: Bool {
        appConfiguration.isEnabled(.remoteSync)
    }
    
    init(
        displayModeUseCase: DisplayModeUseCaseProtocol,
        appConfiguration: AppConfigurationProtocol,
        serverSyncUseCase: ServerSyncUseCaseProtocol,
        analyticsService: AnalyticsServiceProtocol,
        toastProvider: ToastProviderProtocol,
        logger: AppLoggerProtocol
    ) {
        self.displayModeUseCase = displayModeUseCase
        self.appConfiguration = appConfiguration
        self.serverSyncUseCase = serverSyncUseCase
        super.init(analyticsService: analyticsService, toastProvider: toastProvider, logger: logger)
        
        if isRemoteSyncEnabled {
            _setupRemoteSyncObserver()
        }
    }
    
    private func _setupRemoteSyncObserver() {
        serverSyncUseCase.dataChanged
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                guard let self = self else { return }
                
                self.logger.info("CommitmentsViewModel: Received server sync update, reloading data")
                
                Task {
                    await self.onServerDataChanged()
                }
            }
            .store(in: &cancellables)
    }
    
    func onServerDataChanged() async {
        await loadLocalData()
        logger.info("CommitmentsViewModel: Data reloaded successfully after server sync")
    }
    
    func initializeCommitmentsActions(_ actions: CommitmentsPageActionsProtocol) {
        commitmentsActions = actions
    }
    
    func setupDisplayMode() {
        displayMode = displayModeUseCase.displayMode
        loadDataForCurrentMode()
    }
    
    func switchModeTo(_ displayMode: DisplayMode) {
        self.displayMode = displayMode
        displayModeUseCase.setDisplayMode(displayMode)
        commitmentsActions?.onDisplayModeChanged(displayMode)
        loadDataForCurrentMode()
    }
    
    func updateDisplayMode(_ mode: DisplayMode) {
        guard mode != displayMode else {
            return
        }
        
        displayMode = mode
        displayModeUseCase.setDisplayMode(mode)
        loadDataForCurrentMode()
    }
    
    func refresh() async {
        
        await loadLocalData()
        
        guard appConfiguration.isEnabled(.remoteSync) else {
            return
        }
        
        isSyncing = true
        
        do {
            try await serverSyncUseCase.performPullSync()
            await loadLocalData()
        } catch {
            logger.error("CommitmentsViewModel: Manual refresh failed - \(error.localizedDescription)")
        }
        
        isSyncing = false
    }
    
    func loadDataForCurrentMode() {
        fatalError("Subclasses must override loadDataForCurrentMode()")
    }
    
    func loadLocalData() async {
        fatalError("Subclasses must override loadLocalData()")
    }
    
    func getTargetDate() -> Date {
        displayModeUseCase.getTargetDate()
    }
    
    func reloadWidgets() {
        WidgetCenter.shared.reloadAllTimelines()
    }
}
