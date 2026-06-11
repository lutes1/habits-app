//
//  HabitsPage.swift
//  Habits
//
//  Created by Petru Lutenco on 22.04.2025.
//

import SwiftUI
import Core
import Shared
import Domain
import CommonUI

struct HabitsPage: View {
    @State var viewModel: any HabitsViewModelProtocol
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        CommitmentsBasePage(
            title: viewModel.displayMode.localizedTitle,
            pageState: viewModel.pageState,
            isEmpty: viewModel.habits.isEmpty,
            content: {
                ReorderableList(
                    viewModel.habits,
                    onMove: { source, destination in
                        viewModel.reorderHabits(from: source, to: destination)
                    },
                    onArchive: { habitId in
                        viewModel.onHabitArchived(habitId)
                    },
                    onDelete: { habitId in
                        viewModel.onHabitDeleted(habitId)
                    },
                    onRefresh: {
                        await viewModel.refresh()
                    }
                ) { habit in
                    HabitItem(
                        isCompleted: viewModel.isHabitCompleted(habit.id),
                        habit: habit,
                        toggleCompletion: viewModel.toggleHabitCompletion
                    )
                    .contentShape(Rectangle())
                    .onTapGesture {
                        viewModel.showHabitDetails(habit)
                    }
                }
                .safeAreaPadding(.top, 120)
                .safeAreaPadding(.bottom, 100)
                .id(viewModel.displayMode)
            },
            emptyState: {
                VStack(spacing: 20) {
                    Text(LocalizedConstants.startJourney)
                        .themeFont(size: 20)
                        .fontWeight(.medium)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.primary)
                    
                    Text(LocalizedConstants.createFirstHabitMsg)
                        .themeFont(size: 16)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.gray)
                }
                .padding(40)
                .expanded()
            },
            trailingHeader: {
                HStack(alignment: .lastTextBaseline, spacing: 10) {
                    if viewModel.isEarlyMorning {
                        let newMode: DisplayMode = viewModel.displayMode == .today ? .yesterday : .today
                        Button {
                            viewModel.switchModeTo(newMode)
                        } label: {
                            Text(LocalizedConstants.switchTo(newMode.localizedTitle))
                                .themeFont(size: 10).fontWeight(.medium)
                                .foregroundStyle(.primary)
                        }
                        .contentTransition(.numericText())
                    }
                    
                    if viewModel.isSyncing {
                        ProgressView()
                            .controlSize(.small)
                            .transition(.opacity.combined(with: .scale))
                    }
                }
            }
        )
        .animation(.snappy, value: viewModel.displayMode)
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.willEnterForegroundNotification)) { _ in
            viewModel.reload()
        }
        .task {
            await viewModel.loadLocalData()
        }
    }
    
    func onNewHabitCreated(_ newHabit: Habit) {
        viewModel.onNewHabitCreated(newHabit)
    }
    
    func onHabitDeleted(_ habitId: UUID) {
        viewModel.onHabitDeleted(habitId)
    }
    
    func reload() {
        viewModel.reload()
    }
    
    func onDisplayModeChanged(_ mode: DisplayMode) {
        viewModel.updateDisplayMode(mode)
    }
}
