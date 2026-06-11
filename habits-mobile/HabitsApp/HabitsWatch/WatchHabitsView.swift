//
//  WatchHabitsView.swift
//  WatchApp
//

import SwiftUI
import Domain
import CommonUI
import Core

struct WatchHabitsView: View {
    @State var viewModel: any WatchHabitsViewModelProtocol
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.scenePhase) var scenePhase

    var body: some View {
        Group {
            if !viewModel.isLoggedIn {
                VStack(spacing: 16) {
                    Image(systemName: "lock.shield")
                        .themeFont(size: 40)
                        .foregroundColor(.secondary)
                    
                    Text("To log in, please open your mobile app")
                        .multilineTextAlignment(.center)
                        .font(.footnote)
                        .foregroundColor(.secondary)
                }
                .padding()
            } else if viewModel.habits.isEmpty {
                VStack(spacing: 12) {
                    Text("No habits")
                        .font(.headline)
                        .foregroundStyle(.primary)

                    Text("Create habits on your iPhone")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List {
                    ForEach(viewModel.habits) { habit in
                        HabitRow(
                            habit: habit,
                            isCompleted: viewModel.isHabitCompleted(habit.id),
                            colorScheme: colorScheme
                        ) {
                            viewModel.toggleHabitCompletion(for: habit)
                        }
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets(top: 4, leading: 0, bottom: 4, trailing: 0))
                    }
                }
                .listStyle(.plain)
                .transition(.blurReplace)
            }
        }
        .toolbar {
            if viewModel.isSyncing || viewModel.isLoading {
                ToolbarItem(placement: .topBarTrailing) {
                    ProgressView()
                        .controlSize(.mini)
                }
            }
        }
        .task {
            viewModel.loadHabits()
        }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active {
                viewModel.loadHabits()
            }
        }
        .animation(.snappy(duration: 0.3), value: viewModel.isLoading)
        .animation(.snappy(duration: 0.3), value: viewModel.habits.count)
        .animation(.snappy(duration: 0.3), value: viewModel.habits.map { $0.id })
    }
}

struct HabitRow: View {
    let habit: Habit
    let isCompleted: Bool
    let colorScheme: ColorScheme
    let onToggle: () -> Void

    private var normalOpacity: Double {
        colorScheme == .dark ? 0.15 : 0.08
    }

    var body: some View {
        Button(action: onToggle) {
            HStack(spacing: 10) {
                // Completion indicator matching iOS style
                ZStack {
                    if isCompleted {
                        Circle()
                            .fill(Color.primary)
                            .overlay {
                                Image(systemName: "checkmark")
                                    .resizable()
                                    .aspectRatio(contentMode: .fit)
                                    .frame(width: 10, height: 10)
                                    .foregroundStyle(colorScheme == .dark ? .black : .white)
                                    .fontWeight(.bold)
                            }
                            .transition(.scale.combined(with: .opacity))
                    } else {
                        Circle()
                            .strokeBorder(Color.primary, lineWidth: 2.5)
                            .transition(.scale.combined(with: .opacity))
                    }
                }
                .frame(width: 24, height: 24)
                .animation(.snappy(duration: 0.2), value: isCompleted)

                VStack(alignment: .leading, spacing: 2) {
                    Text(habit.title)
                        .themeFont(size: 15)
                        .fontWeight(.medium)
                        .foregroundStyle(.primary)
                        .lineLimit(2)

                    if let description = habit.description {
                        Text(description)
                            .themeFont(size: 13)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background {
                RoundedRectangle(cornerRadius: 12)
                    .fill(.gray.opacity(normalOpacity))
            }
        }
        .buttonStyle(.plain)
    }
}
