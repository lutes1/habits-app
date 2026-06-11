import Foundation
import Domain
import Shared
import WidgetKit

@MainActor
public protocol HabitDetailsPageActionsProtocol {
    func dismiss()
    func reloadHabits()
}

@MainActor
public protocol HabitDetailsViewModelProtocol: ViewModelProtocol {
    var habit: Habit! { get }
    var targetDate: Date { get }
    var dateDisplayString: String { get }
    var isInTitleEditMode: Bool { get }
    
    var streakPercentage: Double { get }
    var completionsCount: Int { get }
    var skippedDaysCount: Int { get }
    var creationDateInfo: String { get }
    
    var activeDays: [Weekday] { get set }
    
    var historyCalendarDays: [CalendarDay] { get }
    var historyCompletedDays: Set<Date> { get }
    
    func initialize(actions: HabitDetailsPageActionsProtocol, habit: Habit, forDate date: Date, isEditMode: Bool)
    func updateHabit(title: String, description: String)
    func saveActiveDays()
    func toggleCompletion(for date: Date)
}

@MainActor
@Observable
class HabitDetailsViewModel: ViewModel, HabitDetailsViewModelProtocol {
    private let _habitsUseCases: HabitsUseCasesProtocol
    private let _watchSynchronizationUseCase: WatchSynchronizationUseCaseProtocol
    private let _appConfiguration: AppConfigurationProtocol
    private let _habitHistoryUseCase: HabitHistoryUseCaseProtocol
    private var _actions: HabitDetailsPageActionsProtocol!
    
    private(set) var habit: Habit!
    private(set) var targetDate: Date = Date()
    private(set) var isInTitleEditMode: Bool = false
    
    private(set) var streakPercentage: Double = 0
    private(set) var completionsCount: Int = 0
    private(set) var skippedDaysCount: Int = 0
    
    private(set) var historyCalendarDays: [CalendarDay] = []
    private(set) var historyCompletedDays: Set<Date> = []
    
    var activeDays: [Weekday] = []
    
    var dateDisplayString: String {
        let calendar = Calendar.current
        if calendar.isDateInToday(targetDate) {
            return LocalizedConstants.today
        } else if calendar.isDateInYesterday(targetDate) {
            return LocalizedConstants.yesterday
        } else {
            let formatter = DateFormatter()
            formatter.dateStyle = .medium
            formatter.timeStyle = .none
            return formatter.string(from: targetDate)
        }
    }

    var creationDateInfo: String {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let createdDate = calendar.startOfDay(for: habit.createdAt)
        
        let components = calendar.dateComponents([.day], from: createdDate, to: today)
        let days = max(0, components.day ?? 0)
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .medium
        dateFormatter.timeStyle = .none
        let dateString = dateFormatter.string(from: habit.createdAt)
        
        return LocalizedConstants.createdDaysAgoInfo(days: days, date: dateString)
    }

    init(
        habitsUseCases: HabitsUseCasesProtocol,
        analyticsService: AnalyticsServiceProtocol,
        toastProvider: ToastProviderProtocol,
        watchSynchronizationUseCase: WatchSynchronizationUseCaseProtocol,
        appConfiguration: AppConfigurationProtocol,
        habitHistoryUseCase: HabitHistoryUseCaseProtocol,
        logger: AppLoggerProtocol
    ) {
        _habitsUseCases = habitsUseCases
        _watchSynchronizationUseCase = watchSynchronizationUseCase
        _appConfiguration = appConfiguration
        _habitHistoryUseCase = habitHistoryUseCase
        super.init(analyticsService: analyticsService, toastProvider: toastProvider, logger: logger)
    }
    
    func initialize(actions: HabitDetailsPageActionsProtocol, habit: Habit, forDate date: Date, isEditMode: Bool) {
        _actions = actions
        self.habit = habit
        self.targetDate = date
        self.isInTitleEditMode = isEditMode
        self.activeDays = habit.activeDays
        
        Task {
            await _loadStatistics()
            await _loadHistory()
        }
    }
    
    func updateHabit(title: String, description: String) {
        guard !habit.isArchived else { return }
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedDescription = description.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !trimmedTitle.isEmpty else { return }
        
        let updatedHabit = habit.clonedWith(
            title: trimmedTitle,
            description: trimmedDescription.isEmpty ? nil : trimmedDescription,
            activeDays: activeDays
        )
        
        _saveHabit(updatedHabit)
    }
    
    func saveActiveDays() {
        guard !habit.isArchived else { return }
        // Immediate save for active days
        let updatedHabit = habit.clonedWith(activeDays: activeDays)
        _saveHabit(updatedHabit)
    }

    func toggleCompletion(for date: Date) {
        guard !habit.isArchived else { return }
        let calendar = Calendar.current
        let normalizedDate = calendar.startOfDay(for: date)
        let today = calendar.startOfDay(for: Date())
        let createdAt = calendar.startOfDay(for: habit.createdAt)
        let weekday = Weekday(from: normalizedDate)
        
        guard normalizedDate <= today else { return }
        guard normalizedDate >= createdAt else { return }
        guard activeDays.contains(weekday) else { return }
        
        Task {
            do {
                let updatedCompletion = try await _habitsUseCases.toggleCompletion(
                    habitId: habit.id,
                    date: normalizedDate
                )
                
                if updatedCompletion.isCompleted {
                    historyCompletedDays.insert(normalizedDate)
                } else {
                    historyCompletedDays.remove(normalizedDate)
                }
                
                await _loadStatistics()
                
                if _appConfiguration.isEnabled(.watchSync) {
                    _watchSynchronizationUseCase.syncCompletion(updatedCompletion)
                }
                
                _ensureWidgetUpdatedOnLeave()
            } catch {
                onError(error, message: LocalizedConstants.unableToUpdateHabit, showToast: true)
            }
        }
        
        hapticFeedback(.light)
    }
    
    private func _saveHabit(_ updatedHabit: Habit) {
        Task {
            do {
                try await _habitsUseCases.updateOrInsert(habit: updatedHabit)
                self.habit = updatedHabit
                await _loadStatistics()
                _actions.reloadHabits()
                if _appConfiguration.isEnabled(.watchSync) {
                    await _watchSynchronizationUseCase.syncHabits()
                }
                _ensureWidgetUpdatedOnLeave()
            } catch {
                onError(error, message: LocalizedConstants.unableToUpdateHabit, showToast: true)
            }
        }
    }
    
    private func _loadStatistics() async {
        do {
            let completions = try await _habitsUseCases.getAllCompletions(forHabitId: habit.id)
            let calendar = Calendar.current
            let today = calendar.startOfDay(for: Date())
            let startDate = calendar.startOfDay(for: habit.createdAt)
            
            // Check if today has a completion with isCompleted = true
            let isTodayCompleted = completions.contains { completion in
                calendar.isDate(completion.date, inSameDayAs: today) && completion.isCompleted
            }
            
            var totalDays = 0
            var daysCompleted = 0
            var daysSkipped = 0
            var currentDate = startDate
            
            while currentDate <= today {
                let isToday = calendar.isDate(currentDate, inSameDayAs: today)
                let isActiveDay = activeDays.contains(Weekday(from: currentDate))
                
                // Find completion for this day
                let completionForDay = completions.first { completion in
                    calendar.isDate(completion.date, inSameDayAs: currentDate)
                }
                
                let isDayCompleted = completionForDay?.isCompleted == true
                
                if isToday {
                    // Today is only included in totalDays/daysCompleted if completed
                    // Today is NEVER counted as skipped
                    if isActiveDay && isTodayCompleted {
                        totalDays += 1
                        daysCompleted += 1
                    }
                } else {
                    // Past active days
                    if isActiveDay {
                        totalDays += 1
                        if isDayCompleted {
                            daysCompleted += 1
                        } else {
                            // No completion or isCompleted = false
                            daysSkipped += 1
                        }
                    }
                }
                
                currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate)!
            }
            
            self.completionsCount = daysCompleted
            self.skippedDaysCount = daysSkipped
            
            // Calculate completion percentage based on total days
            if totalDays > 0 {
                self.streakPercentage = (Double(daysCompleted) / Double(totalDays)) * 100
            } else {
                self.streakPercentage = 0
            }
        } catch {
            logger.error("Failed to load statistics: \(error)")
        }
    }
    
    private func _loadHistory() async {
        do {
            let habitId = habit.id
            let createdAt = habit.createdAt
            
            let historyData = try await _habitHistoryUseCase.execute(
                habitId: habitId,
                createdAt: createdAt,
                referenceDate: Date()
            )
            
            self.historyCalendarDays = historyData.calendarDays
            self.historyCompletedDays = historyData.completedDays
        } catch {
            logger.error("Failed to load history: \(error)")
        }
    }
    
    private func _ensureWidgetUpdatedOnLeave() {
        WidgetCenter.shared.reloadAllTimelines()
    }
}
