//
//  WatchHabitsViewModel.swift
//  Core
//

import Foundation
import Domain
import Shared
import Combine

@MainActor
@Observable
public class WatchHabitsViewModel: WatchHabitsViewModelProtocol {
    private let habitsUseCases: HabitsUseCasesProtocol
    private let watchSyncUseCase: WatchSyncUseCaseProtocol
    private let serverSyncUseCase: ServerSyncUseCaseProtocol
    private let displayModeUseCase: DisplayModeUseCaseProtocol

    public var habits: [Habit] = []
    public var completions: Set<HabitCompletion> = []
    public var isLoading: Bool = false
    public var isSyncing: Bool = false
    public var isLoggedIn: Bool = false
    
    private var cancellables = Set<AnyCancellable>()

    public init(
        habitsUseCases: HabitsUseCasesProtocol,
        watchSyncUseCase: WatchSyncUseCaseProtocol,
        serverSyncUseCase: ServerSyncUseCaseProtocol,
        displayModeUseCase: DisplayModeUseCaseProtocol
    ) {
        self.habitsUseCases = habitsUseCases
        self.watchSyncUseCase = watchSyncUseCase
        self.serverSyncUseCase = serverSyncUseCase
        self.displayModeUseCase = displayModeUseCase
        
        Task {
            await checkLoginStatus()
            if isLoggedIn {
                setupWatchSync()
                loadHabits()
            }
        }
    }

    private func checkLoginStatus() async {
        isLoggedIn = await watchSyncUseCase.isLoggedIn()
    }

    private func setupWatchSync() {
        watchSyncUseCase.setupWatchConnectivity()
        
        // Subscribe to data updates from phone (via Watch Connectivity)
        watchSyncUseCase.dataUpdatedPublisher
            .sink { [weak self] in
                self?.loadHabits()
            }
            .store(in: &cancellables)
            
        // Subscribe to server sync updates
        serverSyncUseCase.dataChanged
            .receive(on: DispatchQueue.main)
            .sink { [weak self] in
                self?.loadHabits(skipSync: true)
            }
            .store(in: &cancellables)
    }

    public func loadHabits() {
        loadHabits(skipSync: false)
    }

    public func loadHabits(skipSync: Bool = false) {
        guard isLoggedIn else {
            habits = []
            completions = []
            return
        }
        
        // If we are not skipping sync (e.g. initial load or foreground), show loading
        if !skipSync {
            isLoading = true
        }

        Task {
            // 1. Load local data immediately
            await loadLocalData()
            
            if !skipSync {
                isLoading = false
                
                // 2. Trigger background sync
                isSyncing = true
                do {
                    try await serverSyncUseCase.performPullSync()
                    // 3. Reload after sync (handled by dataChanged subscription, but we can do it here too to be safe/faster)
                    await loadLocalData()
                } catch {
                    print("WatchHabitsViewModel: Sync failed - \(error)")
                }
                isSyncing = false
            }
        }
    }
    
    private func loadLocalData() async {
        do {
            async let allHabitsTask = habitsUseCases.getHabitsForCurrentMode()
            async let completionsTask = habitsUseCases.getCompletionsForCurrentMode()
            
            let activeHabits = try await allHabitsTask
            let completionsForDate = try await completionsTask

            self.habits = activeHabits.sorted { $0.order < $1.order }
            self.completions = completionsForDate
        } catch {
            print("Failed to load habits: \(error)")
        }
    }

    public func isHabitCompleted(_ habitId: UUID) -> Bool {
        let targetDate = displayModeUseCase.getTargetDate()
        return completions.contains { completion in
            completion.habitId == habitId &&
            Calendar.current.isDate(completion.date, inSameDayAs: targetDate) &&
            completion.isCompleted
        }
    }

    public func toggleHabitCompletion(for habit: Habit) {
        guard isLoggedIn else { return }
        
        let targetDate = displayModeUseCase.getTargetDate()
        toggleCompletion(for: habit, date: targetDate)
    }

    private func toggleCompletion(for habit: Habit, date: Date) {
        Task {
            do {
                // Use the use case to toggle completion (handles DB update + backend push)
                let updatedCompletion = try await habitsUseCases.toggleCompletion(habitId: habit.id, date: date)

                // Reload completions to get updated state
                completions = try await habitsUseCases.getCompletionsForCurrentMode()

                // Sync completion to iPhone via watch sync use case (Watch Connectivity)
                watchSyncUseCase.syncCompletionToPhone(completion: updatedCompletion)
            } catch {
                print("Failed to toggle completion: \(error)")
            }
        }
    }
}
