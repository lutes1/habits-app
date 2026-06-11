//
//  DayCell.swift
//  CommonUI
//

import SwiftUI
import Domain

public struct DayCell: View {
    private let irrelevantDayColor = Color.gray.opacity(0.05)
    private var incompleteDayColor: Color { Color.gray.opacity(0.15) }
    private let completedDayColor = Color.primary
    
    public let day: CalendarDay
    public let isCompleted: Bool
    public let isToday: Bool
    public let firstEntryDate: Date?
    public let dayProgressData: (completed: Int, total: Int)?
    public let colorScheme: ColorScheme
    public let selectedActiveDays: Set<String>?
    public let cellSize: CGFloat
    public let cellDisplayType: CellDisplayType
    public let onTap: (() -> Void)?
    
    public init(
        day: CalendarDay,
        isCompleted: Bool,
        isToday: Bool,
        firstEntryDate: Date?,
        dayProgressData: (completed: Int, total: Int)?,
        colorScheme: ColorScheme,
        selectedActiveDays: Set<String>?,
        cellSize: CGFloat = 14,
        cellDisplayType: CellDisplayType = .status,
        onTap: (() -> Void)? = nil
    ) {
        self.day = day
        self.isCompleted = isCompleted
        self.isToday = isToday
        self.firstEntryDate = firstEntryDate
        self.dayProgressData = dayProgressData
        self.colorScheme = colorScheme
        self.selectedActiveDays = selectedActiveDays
        self.cellSize = cellSize
        self.cellDisplayType = cellDisplayType
        self.onTap = onTap
    }

    private var iconColor: Color {
        !isCompleted ? .gray : colorScheme == .dark ? .black : .white
    }

    public var body: some View {
        Button {
            onTap?()
        } label: {
            RoundedRectangle(cornerRadius: cellSize / 4)
                .fill(shouldShowProgressBar ? Color.gray.opacity(0.2) : backgroundColor)
                .stroke(.black.opacity(0.5), lineWidth: isToday ? 1 : 0)
                .frame(width: cellSize, height: cellSize)
                .animation(.spring(response: 0.6, dampingFraction: 0.8), value: progressRatio)
                .overlay(alignment: .center) {
                    if cellDisplayType == .dateAndStatus {
                        Text("\(day.day)")
                            .themeFont(size: cellSize * 0.32)
                            .fontWeight(.bold)
                            .foregroundStyle(dayNumberColor)
                    } else {
                        if let completed = dayProgressData?.completed, let total = dayProgressData?.total, completed != 0 , completed != total, !isFutureInCurrentMonth, !isFutureAfterCurrentMonth {
                            Text(String(completed))
                                .themeFont(size: cellSize * 0.57)
                                .fontWeight(.bold)
                                .foregroundStyle(.primary.opacity(max(0.5, progressRatio)))
                        }
                    }
                }
                .overlay(alignment: cellDisplayType == .dateAndStatus ? .bottomTrailing : .center) {
                    if shouldShowIcon {
                        Image(systemName: iconName)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .size(cellSize * (cellDisplayType == .dateAndStatus ? 0.2 : 0.6))
                            .foregroundStyle(iconColor.opacity(day.state == CalendarDayCorrelation.previousMonth ? 0.5 : 1.0))
                            .fontWeight(.bold)
                            .padding(cellDisplayType == .dateAndStatus ? 4 : 0)
                    }
                }
                .frame(width: cellSize, height: cellSize)
                .opacity(isOutsideCurrentMonth ? 0.3 : 1)
                .foregroundStyle(.textPrimary)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
    
    private var dayNumberColor: Color {
        if isCompleted {
            return colorScheme == .dark ? .black : .white
        }
        
        let isGrayedOut = isInactiveDay || isBeforeStartDate || isFutureInCurrentMonth || isFutureAfterCurrentMonth
        
        return .gray.opacity(isGrayedOut ? 0.3 : 1)
    }

    private var isOutsideCurrentMonth: Bool {
        let calendar = Calendar.current
        let currentComponents = calendar.dateComponents([.year, .month], from: Date())
        let dayComponents = calendar.dateComponents([.year, .month], from: day.date)
        return currentComponents.year != dayComponents.year || currentComponents.month != dayComponents.month
    }

    private var progressRatio: CGFloat {
        guard let data = dayProgressData, data.total > 0 else { return 0 }
        return min(1.0, CGFloat(data.completed) / CGFloat(data.total))
    }

    private var hasPartialCompletion: Bool {
        guard let data = dayProgressData else { return false }
        return data.completed > 0 && data.completed < data.total
    }

    private var hasNoEntriesApplying: Bool {
        guard let data = dayProgressData else { return !isCompleted }
        return data.total == 0 && !isCompleted
    }

    private var hasSelectedSchedule: Bool {
        selectedActiveDays != nil
    }

    private var isInactiveDay: Bool {
        guard let selectedActiveDays = selectedActiveDays else {
            return false
        }
        
        let weekday = Weekday(from: day.date)
        return !selectedActiveDays.contains(weekday.rawValue)
    }

    private var isBeforeStartDate: Bool {
        guard let firstEntryDate = firstEntryDate else {
            return false
        }
        let calendar = Calendar.current
        let dayStart = calendar.startOfDay(for: day.date)
        let firstEntryStart = calendar.startOfDay(for: firstEntryDate)
        return dayStart < firstEntryStart
    }

    private var isPast: Bool {
        !isToday && (day.state == CalendarDayCorrelation.current || day.state == CalendarDayCorrelation.previousMonth)
    }

    private var isFutureInCurrentMonth: Bool {
        day.state == CalendarDayCorrelation.future
    }

    private var isFutureAfterCurrentMonth: Bool {
        day.state == CalendarDayCorrelation.nextMonth
    }
    
    private var isInThePastMonth: Bool {
        day.state == .previousMonth
    }

    private var shouldShowProgressBar: Bool {
        guard !hasSelectedSchedule else { return false }
        guard !isBeforeStartDate else { return false }
        guard !hasNoEntriesApplying else { return false }
        guard !isFutureInCurrentMonth else { return false }
        return hasPartialCompletion
    }

    private var shouldShowIcon: Bool {
        if isBeforeStartDate { return false }
        if isFutureInCurrentMonth { return false }

        if hasSelectedSchedule {
            if isToday {
                return isCompleted
            } else {
                return cellDisplayType == .status ? true : isCompleted
            }
        } else {
            if hasNoEntriesApplying { return false }
            if shouldShowProgressBar { return false }
            if isCompleted { return true }
            if isPast && !hasPartialCompletion { return true }
            return false
        }
    }

    private var iconName: String {
        isCompleted ? "checkmark" : "minus"
    }

    private var backgroundColor: Color {
        let isIrrelevant = isBeforeStartDate || isFutureAfterCurrentMonth || isFutureInCurrentMonth || isInThePastMonth
        guard !isIrrelevant else {
            return irrelevantDayColor
        }

        if hasSelectedSchedule {
            if isCompleted {
                return completedDayColor.opacity(isInactiveDay ? 0.3 : 1)
            } else {
                return isInactiveDay ? irrelevantDayColor : incompleteDayColor
            }
        } else {
            if hasNoEntriesApplying { return irrelevantDayColor }
            if isCompleted {
                return completedDayColor
            } else {
                return isInactiveDay ? irrelevantDayColor : incompleteDayColor
            }
        }
    }
}
