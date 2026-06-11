import SwiftUI
import Core
import Domain
import Shared
import Charts
import CommonUI

fileprivate enum Focus {
    case title
    case description
}

struct HabitDetailsPage: View {
    @Environment(\.dismiss) private var _dismiss
    @State var viewModel: HabitDetailsViewModelProtocol
    @State private var _currentTitle: String = ""
    @State private var _currentDescription: String = ""
    @FocusState private var _focusedField: Focus?
    @Namespace private var _animation
    @Environment(\.colorScheme) private var colorScheme
    
    var body: some View {
        ZStack(alignment: .top) {
            ScrollView {
                PageContents(pageState: viewModel.pageState) {
                    VStack(alignment: .leading, spacing: 20) {
                        _statisticsView
                        _activeDays
                        _historyView
                    }
                    .padding(20)
                }
            }
            .scrollIndicators(.never)
            .safeAreaPadding(.top, 80)
            
            _navigationBar
        }
        .contentShape(Rectangle())
        .onTapGesture {
            _focusedField = nil
        }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button(LocalizedConstants.done) {
                    _focusedField = nil
                }
                .themeFont(size: 14).fontWeight(.medium)
                .foregroundStyle(Color(.label))
            }
        }
        .onChange(of: _focusedField) { oldValue, newValue in
            guard newValue == nil, oldValue != nil else {
                return
            }
            
            _submitChanges()
        }
        .onAppear {
            if viewModel.isInTitleEditMode {
                _startTitleEditing()
            }
            
            _currentTitle = viewModel.habit.title
            _currentDescription = viewModel.habit.description ?? ""
        }
        .animation(.default, value: _focusedField)
        .pageBackground()
    }
    
    private var _activeDays: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(LocalizedConstants.activeDays)
                .themeFont(size: 20)
                .bold()
            
            WeekDaySelector(selectedDays: $viewModel.activeDays)
                .onChange(of: viewModel.activeDays) { _, _ in
                    viewModel.saveActiveDays()
                }
        }
        .themeFont(size: 16)
        .padding()
        .cardBackground()
        .disabled(viewModel.habit.isArchived)
        .opacity(viewModel.habit.isArchived ? 0.6 : 1)
    }
    
    private var _canNavigateBack: Bool {
        _focusedField == nil
    }
    
    private var _navigationBar: some View {
        HStack(spacing: 16) {
            if _canNavigateBack {
                Image(systemName: "chevron.left")
                    .themeFont(size: 20)
                    .fontWeight(.medium)
                    .foregroundStyle(Color(.label))
                    .transition(.move(edge: .leading).combined(with: .blurReplace).combined(with: .opacity))
            }
            
            VStack(alignment: .leading, spacing: 4) {
                TextField("", text: $_currentTitle)
                    .focused($_focusedField, equals: .title)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .themeFont(size: 24)
                    .fontWeight(.bold)
                    .tint(Color(.label))
                    .disabled(viewModel.habit.isArchived)
                
                HStack(spacing: 8) {
                    if !viewModel.targetDate.isToday {
                        Text(viewModel.dateDisplayString)
                            .themeFont(size: 14)
                            .foregroundStyle(.gray)
                        
                        if !(_currentDescription.isEmpty && _focusedField == nil) {
                            Divider()
                                .frame(height: 14)
                        }
                    }
                    
                    if _focusedField != nil || !_currentDescription.isEmpty {
                        TextField("", text: $_currentDescription)
                            .focused($_focusedField, equals: .description)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .themeFont(size: 14)
                            .foregroundStyle(.gray)
                            .tint(Color(.label))
                            .disabled(viewModel.habit.isArchived)
                            .background(alignment: .leading) {
                                if _currentDescription.isEmpty && _focusedField == .title {
                                    Text(LocalizedConstants.addNotesPlaceholder)
                                        .themeFont(size: 14)
                                        .foregroundStyle(.gray.opacity(0.5))
                                }
                            }
                    }
                }
            }
            .contentTransition(.numericText())
        }
        .overlay(alignment: .leading) {
            if _canNavigateBack {
                Rectangle()
                    .fill(.white.opacity(0.00001))
                    .contentShape(Rectangle())
                    .onTapGesture {
                        _dismiss()
                    }
                    .frame(width: 50)
                    .offset(x: -20)
            }
        }
        .foregroundStyle(Color(.label))
        .padding(20)
        .variableBlurHeader()
        .animation(.default, value: _focusedField)
    }
    
    private func _startTitleEditing() {
        _focusedField = .title
        _currentTitle = viewModel.habit.title
        _currentDescription = viewModel.habit.description ?? ""
    }
    
    private func _submitChanges() {
        if !_currentTitle.isEmpty {
            viewModel.updateHabit(title: _currentTitle, description: _currentDescription)
        } else {
            _currentTitle = viewModel.habit.title
            _currentDescription = viewModel.habit.description ?? ""
        }
        
        _focusedField = nil
    }
    
    private var _historyView: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(_currentMonthTitle)
                .themeFont(size: 20)
                .fontWeight(.bold)
            
            GeometryReader { geometry in
                let availableWidth = geometry.size.width
                let spacing: CGFloat = 8
                let cellSize = (availableWidth - (6 * spacing)) / 7
                
                CalendarGridView(
                    calendarDays: viewModel.historyCalendarDays,
                    completedDays: viewModel.historyCompletedDays,
                    firstEntryDate: viewModel.habit.createdAt,
                    selectedActiveDays: Set(viewModel.habit.activeDays.map { $0.rawValue }),
                    cellSize: cellSize,
                    spacing: spacing,
                    cellDisplayType: .dateAndStatus,
                    showWeekdaysHeader: true,
                    onDayTap: viewModel.habit.isArchived ? nil : { day in
                        viewModel.toggleCompletion(for: day.date)
                    }
                )
                .frame(maxWidth: .infinity)
                .allowsHitTesting(!viewModel.habit.isArchived)
            }
            .frame(height: _historyViewHeight)
        }
        .padding()
        .cardBackground()
        .opacity(viewModel.habit.isArchived ? 0.6 : 1)
    }

    private var _currentMonthTitle: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "LLLL"
        return formatter.string(from: Date()).capitalized
    }

    private var _archivedDateText: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: viewModel.habit.updatedAt)
    }

    private var _startedDateText: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: viewModel.habit.createdAt)
    }
    
    private var _historyViewHeight: CGFloat {
        let spacing: CGFloat = 8
        let cellSize: CGFloat = 40
        let headerHeight = cellSize * 0.7 + spacing
        return headerHeight + (cellSize * 5) + (spacing * 4)
    }
    
    private var _statisticsView: some View {
        VStack(spacing: 20) {
            StatCard(
                title: LocalizedConstants.daysCompleted,
                value: "\(viewModel.completionsCount)",
                icon: "checkmark.circle"
            )
            
            StatCard(
                title: LocalizedConstants.daysSkipped,
                value: "\(viewModel.skippedDaysCount)",
                icon: "xmark.circle"
            )

            StatCard(
                title: LocalizedConstants.completionRate,
                value: String(format: "%.0f%", viewModel.streakPercentage),
                icon: "chart.pie",
                unit: "%"
            )
            
            
            Rectangle()
                .fill(.gray.opacity(0.3))
                .frame(height: 1)
            
            StatCard(
                title: LocalizedConstants.startedOn,
                value: _startedDateText,
                icon: "calendar",
                valueStyle: .secondary
            )

            if viewModel.habit.isArchived {
                StatCard(
                    title: LocalizedConstants.archivedOn,
                    value: _archivedDateText,
                    icon: "archivebox",
                    valueStyle: .secondary
                )
            }
        }
        .padding()
        .cardBackground()
        .contentTransition(.numericText())
        .animation(.default, value: viewModel.completionsCount ^ viewModel.skippedDaysCount)
    }
}

#Preview("Daily Workout - High Stats") {
    HabitDetailsPage(viewModel: MockHabitDetailsViewModel.highCompletionHabit)
}

#Preview("Weekly Meditation - Low Stats") {
    HabitDetailsPage(viewModel: MockHabitDetailsViewModel.lowCompletionHabit)
}

#Preview("Reading Habit - Moderate Stats") {
    HabitDetailsPage(viewModel: MockHabitDetailsViewModel.moderateCompletionHabit)
}

#Preview("Started This Month - Fully Completed") {
    HabitDetailsPage(viewModel: MockHabitDetailsViewModel.startedThisMonthFullyCompleted)
}

#Preview("Started This Month - Partially Completed") {
    HabitDetailsPage(viewModel: MockHabitDetailsViewModel.startedThisMonthPartiallyCompleted)
}

#Preview("Started This Month - Fully Skipped") {
    HabitDetailsPage(viewModel: MockHabitDetailsViewModel.startedThisMonthFullySkipped)
}

#Preview("Started Previous Month - Active Days Variation") {
    HabitDetailsPage(viewModel: MockHabitDetailsViewModel.startedPreviousMonthActiveDaysVariation)
}

#Preview("Started Previous Month - Fully Completed") {
    HabitDetailsPage(viewModel: MockHabitDetailsViewModel.startedPreviousMonthFullyCompleted)
}

#Preview("Started Previous Month - Fully Skipped") {
    HabitDetailsPage(viewModel: MockHabitDetailsViewModel.startedPreviousMonthFullySkipped)
}

@MainActor
private final class MockHabitDetailsViewModel: HabitDetailsViewModelProtocol {
    private enum CompletionPattern {
        case fullyCompleted
        case partiallyCompleted
        case fullySkipped
    }

    func track(event: Shared.AnalyticsEvents) { }
    func hapticFeedback(_ style: Shared.HapticFeedback) { }
    var pageState: PageState = .ready
    var habit: Habit!
    var targetDate: Date
    var dateDisplayString: String
    var isInTitleEditMode: Bool
    var streakPercentage: Double
    var completionsCount: Int
    var skippedDaysCount: Int
    var creationDateInfo: String
    var activeDays: [Weekday]
    var historyCalendarDays: [CalendarDay]
    var historyCompletedDays: Set<Date>
    
    private init(
        habit: Habit,
        targetDate: Date,
        isInTitleEditMode: Bool,
        streakPercentage: Double,
        completionsCount: Int,
        skippedDaysCount: Int,
        activeDays: [Weekday],
        completionPattern: CompletionPattern
    ) {
        
        self.habit = habit
        self.targetDate = targetDate
        self.isInTitleEditMode = isInTitleEditMode
        self.streakPercentage = streakPercentage
        self.completionsCount = completionsCount
        self.skippedDaysCount = skippedDaysCount
        self.activeDays = activeDays
        
        let historyData = Self.makeHistory(
            createdAt: habit.createdAt,
            activeDays: activeDays,
            completionPattern: completionPattern,
            referenceDate: targetDate
        )
        self.historyCalendarDays = historyData.calendarDays
        self.historyCompletedDays = historyData.completedDays
        
        let calendar = Calendar.current
        if calendar.isDateInToday(targetDate) {
            
            self.dateDisplayString = LocalizedConstants.today
        }
        else if calendar.isDateInYesterday(targetDate) {
            
            self.dateDisplayString = LocalizedConstants.yesterday
        }
        else {
            
            let formatter = DateFormatter()
            formatter.dateStyle = .medium
            formatter.timeStyle = .none
            self.dateDisplayString = formatter.string(from: targetDate)
        }
        
        let today = calendar.startOfDay(for: Date())
        let createdDate = calendar.startOfDay(for: habit.createdAt)
        let components = calendar.dateComponents([.day], from: createdDate, to: today)
        let days = max(0, components.day ?? 0)
        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .medium
        dateFormatter.timeStyle = .none
        let dateString = dateFormatter.string(from: habit.createdAt)
        self.creationDateInfo = LocalizedConstants.createdDaysAgoInfo(days: days, date: dateString)
    }
    
    func initialize(actions: HabitDetailsPageActionsProtocol, habit: Habit, forDate date: Date, isEditMode: Bool) {
        
    }
    
    func updateHabit(title: String, description: String) {
        
    }
    
    func saveActiveDays() {
        
    }

    func toggleCompletion(for date: Date) {
        
    }
    
    private static func makeHistory(
        createdAt: Date,
        activeDays: [Weekday],
        completionPattern: CompletionPattern,
        referenceDate: Date
    ) -> (calendarDays: [CalendarDay], completedDays: Set<Date>) {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: referenceDate)
        let monthInterval = calendar.dateInterval(of: .month, for: referenceDate)!
        let startOfMonth = calendar.startOfDay(for: monthInterval.start)
        let endOfMonth = calendar.startOfDay(
            for: calendar.date(byAdding: .day, value: -1, to: monthInterval.end)!
        )
        let startDate = calendar.dateInterval(of: .weekOfYear, for: startOfMonth)!.start
        let endWeekStart = calendar.dateInterval(of: .weekOfYear, for: endOfMonth)!.start
        let endDate = calendar.date(byAdding: .day, value: 6, to: endWeekStart)!
        
        var calendarDays: [CalendarDay] = []
        var currentDate = startDate
        
        while currentDate <= endDate {
            let dayNumber = calendar.component(.day, from: currentDate)
            let state: CalendarDayCorrelation = currentDate > today ? .future : .current
            calendarDays.append(CalendarDay(day: dayNumber, state: state, date: currentDate))
            currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate)!
        }
        
        var completedDays = Set<Date>()
        var eligibleIndex = 0
        let createdStart = calendar.startOfDay(for: createdAt)
        for day in calendarDays {
            let dayStart = calendar.startOfDay(for: day.date)
            guard dayStart <= today else { continue }
            guard dayStart >= createdStart else { continue }
            guard activeDays.contains(Weekday(from: dayStart)) else { continue }
            
            switch completionPattern {
            case .fullyCompleted:
                completedDays.insert(dayStart)
            case .fullySkipped:
                break
            case .partiallyCompleted:
                if eligibleIndex.isMultiple(of: 2) {
                    completedDays.insert(dayStart)
                }
            }
            
            eligibleIndex += 1
        }
        
        return (calendarDays, completedDays)
    }
    
    static var highCompletionHabit: MockHabitDetailsViewModel {
        
        let calendar = Calendar.current
        let createdDate = calendar.date(byAdding: .day, value: -30, to: Date())!
        
        let habit = Habit(
            id: UUID(),
            title: "Daily Workout",
            description: "30 minutes of exercise every day",
            createdAt: createdDate,
            order: 0,
            activeDays: [.monday, .sunday, .tuesday]
        )
        
        return MockHabitDetailsViewModel(
            habit: habit,
            targetDate: Date(),
            isInTitleEditMode: false,
            streakPercentage: 87.5,
            completionsCount: 28,
            skippedDaysCount: 4,
            activeDays: [.monday, .sunday, .tuesday],
            completionPattern: .fullyCompleted
        )
    }
    
    static var lowCompletionHabit: MockHabitDetailsViewModel {
        
        let calendar = Calendar.current
        let createdDate = calendar.date(byAdding: .day, value: -14, to: Date())!
        
        let habit = Habit(
            id: UUID(),
            title: "Weekly Meditation",
            description: nil,
            createdAt: createdDate,
            order: 1,
            activeDays: [.monday, .wednesday, .friday]
        )
        
        return MockHabitDetailsViewModel(
            habit: habit,
            targetDate: Date(),
            isInTitleEditMode: false,
            streakPercentage: 25.0,
            completionsCount: 1,
            skippedDaysCount: 3,
            activeDays: [.monday, .wednesday, .friday],
            completionPattern: .fullySkipped
        )
    }
    
    static var moderateCompletionHabit: MockHabitDetailsViewModel {
        
        let calendar = Calendar.current
        let createdDate = calendar.date(byAdding: .day, value: -60, to: Date())!
        
        let habit = Habit(
            id: UUID(),
            title: "Read for 20 minutes",
            description: "Reading before bed helps improve sleep quality",
            createdAt: createdDate,
            order: 2,
            activeDays: [.monday, .tuesday, .wednesday, .thursday, .friday]
        )
        
        return MockHabitDetailsViewModel(
            habit: habit,
            targetDate: Date(),
            isInTitleEditMode: false,
            streakPercentage: 65.0,
            completionsCount: 28,
            skippedDaysCount: 15,
            activeDays: [.monday, .tuesday, .wednesday, .thursday, .friday],
            completionPattern: .partiallyCompleted
        )
    }
    
    static var startedThisMonthFullyCompleted: MockHabitDetailsViewModel {
        let calendar = Calendar.current
        let createdDate = calendar.date(byAdding: .day, value: -10, to: Date())!
        
        let habit = Habit(
            id: UUID(),
            title: "Hydrate",
            description: "Drink 2 liters of water",
            createdAt: createdDate,
            order: 3,
            activeDays: [.monday, .tuesday, .wednesday, .thursday, .friday]
        )
        
        return MockHabitDetailsViewModel(
            habit: habit,
            targetDate: Date(),
            isInTitleEditMode: false,
            streakPercentage: 100.0,
            completionsCount: 10,
            skippedDaysCount: 0,
            activeDays: habit.activeDays,
            completionPattern: .fullyCompleted
        )
    }
    
    static var startedThisMonthPartiallyCompleted: MockHabitDetailsViewModel {
        let calendar = Calendar.current
        let createdDate = calendar.date(byAdding: .day, value: -12, to: Date())!
        
        let habit = Habit(
            id: UUID(),
            title: "Stretch",
            description: "10-minute mobility routine",
            createdAt: createdDate,
            order: 4,
            activeDays: [.monday, .wednesday, .friday, .sunday]
        )
        
        return MockHabitDetailsViewModel(
            habit: habit,
            targetDate: Date(),
            isInTitleEditMode: false,
            streakPercentage: 50.0,
            completionsCount: 6,
            skippedDaysCount: 6,
            activeDays: habit.activeDays,
            completionPattern: .partiallyCompleted
        )
    }
    
    static var startedThisMonthFullySkipped: MockHabitDetailsViewModel {
        let calendar = Calendar.current
        let createdDate = calendar.date(byAdding: .day, value: -14, to: Date())!
        
        let habit = Habit(
            id: UUID(),
            title: "Early Run",
            description: "30 min before work",
            createdAt: createdDate,
            order: 5,
            activeDays: [.tuesday, .thursday, .saturday]
        )
        
        return MockHabitDetailsViewModel(
            habit: habit,
            targetDate: Date(),
            isInTitleEditMode: false,
            streakPercentage: 0.0,
            completionsCount: 0,
            skippedDaysCount: 8,
            activeDays: habit.activeDays,
            completionPattern: .fullySkipped
        )
    }
    
    static var startedPreviousMonthActiveDaysVariation: MockHabitDetailsViewModel {
        let calendar = Calendar.current
        let createdDate = calendar.date(byAdding: .day, value: -45, to: Date())!
        
        let habit = Habit(
            id: UUID(),
            title: "Weekend Hike",
            description: "Outdoor time on weekends",
            createdAt: createdDate,
            order: 6,
            activeDays: [.saturday, .sunday]
        )
        
        return MockHabitDetailsViewModel(
            habit: habit,
            targetDate: Date(),
            isInTitleEditMode: false,
            streakPercentage: 70.0,
            completionsCount: 6,
            skippedDaysCount: 3,
            activeDays: habit.activeDays,
            completionPattern: .partiallyCompleted
        )
    }

    static var startedPreviousMonthFullyCompleted: MockHabitDetailsViewModel {
        let calendar = Calendar.current
        let createdDate = calendar.date(byAdding: .day, value: -40, to: Date())!
        
        let habit = Habit(
            id: UUID(),
            title: "Journal",
            description: "5-minute reflection",
            createdAt: createdDate,
            order: 7,
            activeDays: [.monday, .tuesday, .wednesday, .thursday, .friday, .saturday, .sunday]
        )
        
        return MockHabitDetailsViewModel(
            habit: habit,
            targetDate: Date(),
            isInTitleEditMode: false,
            streakPercentage: 100.0,
            completionsCount: 30,
            skippedDaysCount: 0,
            activeDays: habit.activeDays,
            completionPattern: .fullyCompleted
        )
    }
    
    static var startedPreviousMonthFullySkipped: MockHabitDetailsViewModel {
        let calendar = Calendar.current
        let createdDate = calendar.date(byAdding: .day, value: -50, to: Date())!
        
        let habit = Habit(
            id: UUID(),
            title: "No Sugar",
            description: "Skip sweets",
            createdAt: createdDate,
            order: 8,
            activeDays: [.monday, .tuesday, .wednesday, .thursday, .friday]
        )
        
        return MockHabitDetailsViewModel(
            habit: habit,
            targetDate: Date(),
            isInTitleEditMode: false,
            streakPercentage: 0.0,
            completionsCount: 0,
            skippedDaysCount: 20,
            activeDays: habit.activeDays,
            completionPattern: .fullySkipped
        )
    }
}
