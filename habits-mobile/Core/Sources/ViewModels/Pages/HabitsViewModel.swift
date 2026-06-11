//
//  HabitsViewModel.swift
//  Core
//
//  Created by Petru Lutenco on 22.04.2025.
//

import Foundation
import Domain
import Shared
import WidgetKit
import Combine

@MainActor
public protocol HabitsPageActionsProtocol {
    func showHabitDetails(_ habit: Habit, forDate date: Date)
    func showHome()
}

@MainActor
public protocol HabitsViewModelProtocol: CommitmentsViewModelProtocol {
    var habits: [Habit] { get }
    var allDisplayModes: [DisplayMode] { get }

    func initialize(actions: HabitsPageActionsProtocol, commitmentsActions: CommitmentsPageActionsProtocol)
    func showHabitDetails(_ habit: Habit)
    func showHome()
    func onNewHabitCreated(_ habit: Habit)
    func onHabitArchived(_ habitId: UUID)
    func onHabitDeleted(_ habitId: UUID)
    func toggleHabitCompletion(for habit: Habit)
    func isHabitCompleted(_ habitId: UUID) -> Bool
    func reorderHabits(from source: IndexSet, to destination: Int)
}

@MainActor
@Observable
class HabitsViewModel: CommitmentsViewModel, HabitsViewModelProtocol {
    private var _actions: HabitsPageActionsProtocol!
    private var _completions: Set<HabitCompletion> = []
    private let _habitsUseCases: HabitsUseCasesProtocol
    private let _localStorageRepository: LocalStorageRepositoryProtocol
    private let _watchSyncUseCase: WatchSynchronizationUseCaseProtocol
    private var _areWidgetsUpToDate: Bool = true

    public var habits: [Habit] = []

    public var allDisplayModes: [DisplayMode] {
        DisplayMode.allCases.filter {
            $0 != displayMode && ($0 != .yesterday || isEarlyMorning)
        }
    }

    init(
        habitsUseCases: HabitsUseCasesProtocol,
        localStorageRepository: LocalStorageRepositoryProtocol,
        watchSyncUseCase: WatchSynchronizationUseCaseProtocol,
        serverSyncUseCase: ServerSyncUseCaseProtocol,
        displayModeUseCase: DisplayModeUseCaseProtocol,
        appConfiguration: AppConfigurationProtocol,
        analyticsService: AnalyticsServiceProtocol,
        toastProvider: ToastProviderProtocol,
        logger: AppLoggerProtocol
    ) {
        _habitsUseCases = habitsUseCases
        _localStorageRepository = localStorageRepository
        _watchSyncUseCase = watchSyncUseCase
        
        super.init(
            displayModeUseCase: displayModeUseCase,
            appConfiguration: appConfiguration,
            serverSyncUseCase: serverSyncUseCase,
            analyticsService: analyticsService,
            toastProvider: toastProvider,
            logger: logger
        )

        if appConfiguration.isEnabled(.watchSync) {
            _setupWatchCompletionObserver()
        }
    }

    private func _setupWatchCompletionObserver() {
        _watchSyncUseCase.onWatchCompletionChanged = { [weak self] in
            Task { @MainActor in
                await self?.reloadCompletions()
            }
        }
    }
    
    override func onServerDataChanged() async {
        await super.onServerDataChanged()
        
        logger.info("HabitsViewModel: Server data changed, triggering Watch sync")
        await _sync()
    }

    private func reloadCompletions() async {
        do {
            _completions = try await _habitsUseCases.getCompletionsForCurrentMode()
            logger.info("HabitsViewModel: Completions reloaded after watch update")
        } catch {
            logger.error("HabitsViewModel: Failed to reload completions after watch update - \(error.localizedDescription)")
        }
    }
    
    public override func setupDisplayMode() {
        super.setupDisplayMode()
        
        if isRemoteSyncEnabled {
            _watchSyncUseCase.syncDisplayMode(displayMode.rawValue)
        }
    }

    public override func switchModeTo(_ displayMode: DisplayMode) {
        super.switchModeTo(displayMode)
        
        if isRemoteSyncEnabled {
            _watchSyncUseCase.syncDisplayMode(displayMode.rawValue)
        }
        
        reloadWidgets()
    }
    
    public func reload() {
        setupDisplayMode()
    }
    
    private func _performFullReload(for date: Date) {
        targetDate = date
        pageState = .loading

        Task {
            // Load local data first to show immediately
            await loadLocalData()
            
            pageState = .ready

            logger.info("HabitsViewModel: Local habits loaded successfully for date \(self.targetDate)")
            
            // Now sync in background and reload
            if appConfiguration.isEnabled(.remoteSync) {
               await _pullRemoteData()
            }
        }

        Task {
            await _sync()
        }
    }
    
    private func _pullRemoteData() async {
        isSyncing = true
        
        do {
            try await serverSyncUseCase.performPullSync()
            
            // Reload data after sync completes
            await loadLocalData()
            
            logger.info("HabitsViewModel: Habits reloaded after sync for date \(self.targetDate)")
        } catch {
            // Don't show error for background sync failures
            logger.error("HabitsViewModel: Background sync failed - \(error.localizedDescription)")
        }
        
        isSyncing = false
    }
    
    override func loadLocalData() async {
        do {
            async let allHabitsTask = try await _habitsUseCases.getHabitsForCurrentMode()
            async let completionsTask = try await _habitsUseCases.getCompletionsForCurrentMode()

            let filteredHabits = try await allHabitsTask
            let completions = try await completionsTask

            self.habits = filteredHabits.sorted { $0.order < $1.order }
            self._completions = completions
        } catch {
            logger.error("HabitsViewModel: Failed to load data - \(error.localizedDescription)")
            if pageState == .loading {
                 onError(error, message: "Unable to load initial state, please try again later", showToast: true)
            }
        }
    }
    
    public override func loadDataForCurrentMode() {
        targetDate = getTargetDate()
        _performFullReload(for: targetDate)
    }
    
    public func initialize(actions: HabitsPageActionsProtocol, commitmentsActions: CommitmentsPageActionsProtocol) {
        _actions = actions
        initializeCommitmentsActions(commitmentsActions)
        setupDisplayMode()
    }
    
    public override func updateDisplayMode(_ mode: DisplayMode) {
        super.updateDisplayMode(mode)
        
        if isRemoteSyncEnabled {
            _watchSyncUseCase.syncDisplayMode(mode.rawValue)
        }
    }
    
    func showHabitDetails(_ habit: Habit) {
        _actions.showHabitDetails(habit, forDate: targetDate)
    }
    
    func showHome() {
        _actions.showHome()
    }
    
    func onNewHabitCreated(_ habit: Habit) {
        // Find max order and add new habit at bottom
        let maxOrder = habits.map { $0.order }.max() ?? -1
        let habitWithOrder = habit.clonedWith(order: maxOrder + 1)

        // Check if the habit is active on the current day
        let currentWeekday = Weekday(from: targetDate)
        let isActiveToday = habitWithOrder.activeDays.contains(currentWeekday)

        // Add to list if active on current day
        if isActiveToday {
            habits.append(habitWithOrder)
        } else {
            // Show toast indicating when the habit will appear
            if let nextDay = Weekday.nextWeekday(from: currentWeekday, in: habitWithOrder.activeDays) {
                toastProvider.showToast(message: "The habit was successfully added, see it on \(nextDay.fullName)", duration: 3.5)
            }
        }

        Task {
            do {
                // Save only the new habit - no need to update existing habits
                try await _habitsUseCases.updateOrInsert(habit: habitWithOrder)
                await _sync()
            } catch {
                onError(error, message: "Unable to store the habit, please try again later")
                reload()
            }
        }
    }
    
    func onHabitDeleted(_ habitId: UUID) {
        guard let deletedHabit = habits.first(where: { $0.id == habitId }) else { return }

        habits.removeAll { $0.id == habitId }

        Task {
            do {
                try await _habitsUseCases.remove(habitWithId: habitId)
                
                if isRemoteSyncEnabled {
                    _watchSyncUseCase.deleteHabit(habitId: habitId)
                }
                
                reloadWidgets()
            } catch {
                habits.append(deletedHabit)
                onError(error, message: "Unable to delete the habit, please try again later")
            }
        }

    }

    func onHabitArchived(_ habitId: UUID) {
        guard let archivedHabit = habits.first(where: { $0.id == habitId }) else { return }

        habits.removeAll { $0.id == habitId }

        Task {
            do {
                try await _habitsUseCases.archive(habitWithId: habitId)

                if isRemoteSyncEnabled {
                    _watchSyncUseCase.deleteHabit(habitId: habitId)
                }

                reloadWidgets()
            } catch {
                habits.append(archivedHabit)
                onError(error, message: "Unable to archive the habit, please try again later")
            }
        }
    }
    
    func toggleHabitCompletion(for habit: Habit) {
        _toggleCompletion(for: habit)
        hapticFeedback(.light)
    }
    
    func isHabitCompleted(_ habitId: UUID) -> Bool {
        return _completions.contains { completion in
            completion.habitId == habitId && 
            Calendar.current.isDate(completion.date, inSameDayAs: targetDate) &&
            completion.isCompleted
        }
    }
    
    func reorderHabits(from source: IndexSet, to destination: Int) {
        habits.move(fromOffsets: source, toOffset: destination)

        var updatedHabits: [Habit] = []
        for (index, habit) in habits.enumerated() {
            let updatedHabit = habit.clonedWith(order: index)
            habits[index] = updatedHabit
            updatedHabits.append(updatedHabit)
        }

        Task {
            do {
                // Update all habits first
                for habit in updatedHabits {
                    try await _habitsUseCases.updateOrInsert(habit: habit)
                }
                
                // Then sync once after all updates
                await _sync()
            } catch {
                onError(message: "Unable to save habit order, please try again later", showToast: true)
                reload()
            }
        }

        hapticFeedback(.light)
    }
    
    private func _toggleCompletion(for habit: Habit) {
        // Find existing completion for this habit and date
        let existingCompletion = _completions.first { 
            $0.habitId == habit.id && Calendar.current.isDate($0.date, inSameDayAs: targetDate) 
        }
        
        let optimisticCompletion: HabitCompletion
        
        if let existing = existingCompletion {
            // Toggle existing completion
            optimisticCompletion = existing.clonedWith(isCompleted: !existing.isCompleted)
            
            // Optimistically update UI
            _completions.remove(existing)
            _completions.insert(optimisticCompletion)
        } else {
            // Create new completion if none exists
            optimisticCompletion = HabitCompletion(
                id: UUID(),
                habitId: habit.id,
                date: targetDate,
                isCompleted: true,
                updatedAt: Date()
            )
            
            // Optimistically update UI
            _completions.insert(optimisticCompletion)
        }
        
        // Now perform the actual save in the background
        Task {
            do {
                let updatedCompletion = try await _habitsUseCases.toggleCompletion(habitId: habit.id, date: targetDate)
                
                // Replace optimistic completion with real one from database
                // Remove by ID to handle both update (same ID) and create (different ID) cases
                _completions = _completions.filter { $0.id != optimisticCompletion.id }
                _completions.insert(updatedCompletion)
                
                if self.isRemoteSyncEnabled {
                    _watchSyncUseCase.syncCompletion(updatedCompletion)
                }
                
                await _sync()
            } catch {
                // Rollback optimistic update
                _completions.remove(optimisticCompletion)
                if let existing = existingCompletion {
                    _completions.insert(existing)
                }
                
                onError(error, message: "Unable to update the habit completion, please try again later", showToast: true)
            }
        }
        
        hapticFeedback(.light)
    }
    
    private func _sync() async {
        if isRemoteSyncEnabled {
            await _watchSyncUseCase.syncHabits()
            await _watchSyncUseCase.syncCompletions(date: targetDate)
        }
        
        reloadWidgets()
    }
}
