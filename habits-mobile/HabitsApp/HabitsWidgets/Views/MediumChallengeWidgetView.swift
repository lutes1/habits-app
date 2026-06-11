//
//  MediumChallengeWidgetView.swift
//  HabitWidgetExtension
//

import SwiftUI
import WidgetKit
import AppIntents
import Domain
import CommonUI
import Core

struct MediumChallengeWidgetView: View {
    let entry: ChallengeWidgetEntry
    @Environment(\.colorScheme) var colorScheme

    private let calendarDaysUseCase: CalendarDaysUseCaseProtocol = CalendarDaysUseCase()

    var body: some View {
        GeometryReader { geometry in
            let spacing: CGFloat = 12
            let leftWidth = (geometry.size.width - spacing) * 0.42

            VStack(spacing: 8) {
                Text(entry.challengeTitle ?? LocalizedConstants.widgetSelectChallenge)
                    .themeFont(size: 14)
                    .fontWeight(.bold)
                    .minimumScaleFactor(0.5)
                    .lineLimit(2)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .foregroundStyle(entry.challengeTitle == nil
                        ? AnyShapeStyle(.textPrimary.opacity(0.3))
                        : AnyShapeStyle(.textPrimary)
                    )

                HStack(spacing: spacing) {
                    SmallChallengeWidgetView(entry: entry, showTitle: false)
                        .frame(width: leftWidth)

                    ChallengeCalendarWidgetView(entry: entry, calendarDays: calendarDays)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .foregroundStyle(.textPrimary)
    }

    private var calendarDays: [CalendarDay] {
        calendarDaysUseCase.execute(for: entry.date)
    }
}

private struct ChallengeCalendarWidgetView: View {
    let entry: ChallengeWidgetEntry
    let calendarDays: [CalendarDay]

    var body: some View {
        VStack(spacing: 4) {
            if let challengeId = entry.challengeId {
                Button(intent: _toggleIntent(challengeId: challengeId)) {
                    _calendarGrid
                }
                .buttonStyle(.plain)
            } else {
                _calendarGrid
            }
        }
    }

    private var _calendarGrid: some View {
        CalendarGridView(
            calendarDays: calendarDays,
            completedDays: _completedDates(from: entry.completedDays, calendarDays: calendarDays),
            firstEntryDate: entry.firstEntryDate,
            cellSize: 14,
            spacing: 4,
            referenceDate: entry.date
        )
    }

    private func _toggleIntent(challengeId: String) -> ToggleChallengeCompletionIntent {
        let intent = ToggleChallengeCompletionIntent()
        intent.challengeId = challengeId

        let formatter = ISO8601DateFormatter()
        intent.dateString = formatter.string(from: entry.date)

        return intent
    }

    private func _completedDates(from completedDays: Set<Int>, calendarDays: [CalendarDay]) -> Set<Date> {
        let calendar = Calendar.current
        return Set(calendarDays.filter { completedDays.contains($0.day) && $0.state == .current }
            .map { calendar.startOfDay(for: $0.date) })
    }
}
