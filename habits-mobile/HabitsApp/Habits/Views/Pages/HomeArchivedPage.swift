//
//  HomeArchivedPage.swift
//  Habits
//
//  Created by Codex on 03.12.2025.
//

import SwiftUI
import Core
import CommonUI
import Shared
import Domain

struct HomeArchivedPage: View {
    @State var viewModel: HomeArchivedViewModelProtocol
    @State private var _selectedSection: ArchivedSection = .habits
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            _header(title: LocalizedConstants.archiveTab)
                .padding(.horizontal)
            
            Picker("", selection: $_selectedSection) {
                ForEach(ArchivedSection.allCases) { section in
                    Text(section.title)
                        .tag(section)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)
            
            PageContents(pageState: viewModel.pageState, hideLoadingIndicator: false) {
                Group {
                    switch _selectedSection {
                    case .habits:
                        _habitsList
                    case .challenges:
                        _challengesList
                    }
                }
            }
            .expanded()
        }
        .pageBackground()
    }
    
    private var _habitsList: some View {
        ReorderableList(
            viewModel.archivedHabits,
            onDelete: { habitId in
                viewModel.deleteHabit(habitId)
            },
        ) { habit in
            ArchivedHabitRow(habit: habit)
                .contentShape(Rectangle())
                .onTapGesture {
                    viewModel.openHabit(habit)
                }
        }
    }
    
    private var _challengesList: some View {
        ReorderableList(
            viewModel.archivedChallenges,
            onDelete: { challengeId in
                viewModel.deleteChallenge(challengeId)
            },
        ) { challenge in
            ArchivedChallengeRow(challenge: challenge)
                .contentShape(Rectangle())
                .onTapGesture {
                    viewModel.openChallenge(challenge)
                }
        }
    }
    
    private func _header(title: String) -> some View {
        HStack(spacing: 12) {
            Button {
                viewModel.dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .themeFont(size: 18)
                    .fontWeight(.medium)
            }
            .buttonStyle(.plain)
            .overlay(alignment: .leading) {
                Rectangle()
                    .fill(.white.opacity(0.00001))
                    .contentShape(Rectangle())
                    .onTapGesture {
                        viewModel.dismiss()
                    }
                    .frame(width: 50)
                    .offset(x: -20)
            }
            
            Text(title)
                .themeFont(size: 24)
                .fontWeight(.bold)
            
            Spacer()
        }
        .foregroundStyle(.primary)
    }
}

private enum ArchivedSection: String, CaseIterable, Identifiable {
    case habits
    case challenges
    
    var id: String { rawValue }
    
    var title: String {
        switch self {
        case .habits:
            return LocalizedConstants.habitsTab
        case .challenges:
            return LocalizedConstants.challengesTab
        }
    }
}

private struct ArchivedHabitRow: View {
    let habit: Habit
    
    var body: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text(habit.title)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .themeFont(size: 16)
                    .fontWeight(.medium)
                    .foregroundStyle(.primary)
                
                if let description = habit.description {
                    Text(description)
                        .themeFont(size: 14)
                        .fontWeight(.medium)
                        .foregroundStyle(.gray)
                }
            }
            .frame(height: 34, alignment: .center)
        }
        .padding()
        .expanded()
        .cardBackground()
    }
}

private struct ArchivedChallengeRow: View {
    let challenge: Challenge
    
    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text(challenge.title)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .themeFont(size: 16)
                    .fontWeight(.medium)
                    .foregroundStyle(.primary)
                
                if let description = challenge.description {
                    Text(description)
                        .themeFont(size: 14)
                        .fontWeight(.medium)
                        .foregroundStyle(.gray)
                }
            }
            .frame(height: 34, alignment: .center)
            
            if challenge.state == .failed {
                _statusBadge(text: "Failed", color: .red)
            }
        }
        .padding()
        .expanded()
        .cardBackground()
    }
    
    private func _statusBadge(text: String, color: Color) -> some View {
        Text(text)
            .themeFont(size: 10)
            .fontWeight(.medium)
            .foregroundStyle(color)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(color.opacity(0.12))
            .clipShape(Capsule())
    }
}

#Preview("Home Archived") {
    let viewModel = MockHomeArchivedViewModel()
    return HomeArchivedPage(viewModel: viewModel)
}

@MainActor
private final class MockHomeArchivedViewModel: HomeArchivedViewModelProtocol {
    var pageState: PageState = .ready
    var archivedHabits: [Habit] = [
        Habit(id: UUID(), title: "Evening walk", description: "30 minutes", updatedAt: Date()),
        Habit(id: UUID(), title: "Read a book", description: nil, updatedAt: Date())
    ]
    var archivedChallenges: [Challenge] = [
        Challenge(id: UUID(), title: "30-Day Yoga", description: "Stretch daily", updatedAt: Date(), days: 30),
        Challenge(id: UUID(), title: "No Sugar Week", description: nil, updatedAt: Date(), days: 7, state: .failed)
    ]
    func initialize(actions: HomeArchivedPageActionsProtocol) { }
    func refresh() async { }
    func deleteHabit(_ habitId: UUID) { }
    func deleteChallenge(_ challengeId: UUID) { }
    func openHabit(_ habit: Habit) { }
    func openChallenge(_ challenge: Challenge) { }
    func dismiss() { }
    func track(event: Shared.AnalyticsEvents) { }
    func hapticFeedback(_ style: Shared.HapticFeedback) { }
}
