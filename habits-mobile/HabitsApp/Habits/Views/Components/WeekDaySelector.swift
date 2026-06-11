//
//  WeekDaySelector.swift
//  Habits
//

import SwiftUI
import Domain
import Foundation

struct WeekDaySelector: View {
    @Binding var selectedDays: [Weekday]

    private var days: [Weekday] {
        // For locale-aware ordering, we'll use a predefined order
        // Starting with the locale's first weekday
        let allDays: [Weekday] = [.monday, .tuesday, .wednesday, .thursday, .friday, .saturday, .sunday]
        
        let firstWeekday = Calendar.current.firstWeekday
        
        // Map Calendar.firstWeekday (1=Sunday, 2=Monday, etc.) to Weekday enum
        let startDay: Weekday
            switch firstWeekday {
            case 1: startDay = .sunday
            case 2: startDay = .monday
            case 3: startDay = .tuesday
            case 4: startDay = .wednesday
            case 5: startDay = .thursday
            case 6: startDay = .friday
            case 7: startDay = .saturday
            default: startDay = .monday
        }
        
        // Find the index of the start day
        guard let firstIndex = allDays.firstIndex(of: startDay) else {
            return allDays
        }

        // Rotate array so it starts with locale's first day
        return Array(allDays[firstIndex...]) + Array(allDays[..<firstIndex])
    }

    var body: some View {
        HStack(spacing: 8) {
            ForEach(days, id: \.self) { day in
                DayButton(
                    day: day,
                    isSelected: selectedDays.contains(day)
                ) {
                    if selectedDays.contains(day), selectedDays.count == 1 {
                        return
                    }
                    
                    toggleDay(day)
                }
            }
        }
    }

    private func toggleDay(_ day: Weekday) {
        if let index = selectedDays.firstIndex(of: day) {
            selectedDays.remove(at: index)
        } else {
            selectedDays.append(day)
        }
    }
}

private struct DayButton: View {
    
    @Environment(\.theme) var _theme
    @Environment(\.colorScheme) var _colorScheme
    
    var unselectedDayColor: Color {
        _colorScheme == .light ?
            _theme.colorPalette.nestedCardUnselectedBackgroundLight :
            _theme.colorPalette.nestedCardUnselectedBackgroundDark
    }
    
    var selectedDayColor: Color {
        _colorScheme == .light ?
            _theme.colorPalette.nestedCardSelectedBackgroundLight :
            _theme.colorPalette.nestedCardSelectedBackgroundDark
    }
    
    var textColor: Color {
        _colorScheme == .light ?
            _theme.colorPalette.backgroundDark :
            _theme.colorPalette.backgroundLight
    }
    
    let day: Weekday
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(_localizedShortName(for: day))
                .themeFont(size: 14)
                .fontWeight(.medium)
                .foregroundStyle(isSelected ? textColor : textColor.opacity(0.3))
                .frame(maxWidth: .infinity)
                .frame(height: 40)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(isSelected ? selectedDayColor : unselectedDayColor)
                )
        }
    }

    private func _localizedShortName(for day: Weekday) -> String {
        let formatter = DateFormatter()
        formatter.locale = .current
        let symbols = formatter.veryShortWeekdaySymbols ?? []
        let index = day.weekdayNumber - 1
        if index >= 0 && index < symbols.count {
            return symbols[index]
        }
        return day.shortName
    }
}
