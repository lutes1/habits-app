//
//  ChallengesPage.swift
//  Habits
//
//  Created by AI on 01.12.2025.
//

import SwiftUI
import Core
import Shared
import Domain
import CommonUI
import ConfettiSwiftUI

struct ChallengesPage: View {
    @State var viewModel: ChallengesViewModelProtocol
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        CommitmentsBasePage(
            title: viewModel.displayMode.localizedTitle,
            pageState: viewModel.pageState,
            isEmpty: viewModel.challenges.isEmpty,
            content: {
                ReorderableList(
                    viewModel.challenges,
                    onMove: { source, destination in
                        viewModel.reorderChallenges(from: source, to: destination)
                    },
                    onArchive: { challengeId in
                        viewModel.onChallengeArchived(challengeId)
                    },
                    onDelete: { challengeId in
                        viewModel.deleteChallenge(challengeId)
                    },
                    onRefresh: {
                        await viewModel.refresh()
                    }
                ) { challenge in
                    _challengeCard(challenge)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            viewModel.showChallengeDetails(challenge)
                        }
                }
                .safeAreaPadding(.top, 120)
                .safeAreaPadding(.bottom, 100)
                .id(viewModel.displayMode)
            },
            emptyState: {
                VStack(spacing: 20) {
                    Text(LocalizedConstants.startFirstChallenge)
                        .themeFont(size: 20)
                        .fontWeight(.medium)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.primary)
                    
                    Text(LocalizedConstants.createChallengeMsg)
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
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.willEnterForegroundNotification)) { _ in
            viewModel.reload()
        }
        .animation(.snappy, value: viewModel.displayMode)
        .animation(.snappy, value: viewModel.challenges)
    }
    
    private func _challengeCard(_ challenge: Challenge) -> some View {
        let isCompleted = viewModel.isChallengeCompleted(challenge.id)
        let remainingDays = viewModel.getRemainingDays(for: challenge)
        let cardState = viewModel.cardState(for: challenge)

        return ChallengeCardView(
            challenge: challenge,
            isCompleted: isCompleted,
            remainingDays: remainingDays,
            cardState: cardState,
            onToggleCompletion: {
                viewModel.toggleChallengeCompletion(for: challenge)
            }
        )
    }
    
    func onNewChallengeCreated(_ newChallenge: Challenge) {
        viewModel.onNewChallengeCreated(newChallenge)
    }

    func onChallengeArchived(_ challengeId: UUID) {
        viewModel.onChallengeArchived(challengeId)
    }
    
    func reload() {
        viewModel.reload()
    }
    
    func onDisplayModeChanged(_ mode: DisplayMode) {
        viewModel.updateDisplayMode(mode)
    }
    
}

private struct ChallengeCardView: View {
    let challenge: Challenge
    let isCompleted: Bool
    let remainingDays: Int
    let cardState: ChallengeCardState
    let onToggleCompletion: () -> Void

    @State private var didTriggerConfetti = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 16) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(challenge.title)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .themeFont(size: 16).fontWeight(.medium)
                        .foregroundStyle(.primary)

                    if let description = challenge.description {
                        Text(description)
                            .themeFont(size: 14).fontWeight(.medium)
                            .foregroundStyle(.gray)
                    }
                }
                .frame(height: 34, alignment: .center)
                
                ZStack {
                    if cardState.showsCheckbox {
                        CompletionIndicatorView(
                            toggled: isCompleted
                        )
                        .animation(.snappy(duration: 0.2), value: isCompleted)
                    }
                }
                .onChange(of: isCompleted) { _, newValue in
                    if newValue, challenge.state == .pendingCompletion {
                        didTriggerConfetti = true
                    }
                }
                .confettiCannon(
                    trigger: $didTriggerConfetti,
                    num: 100,
                    confettiSize: 8,
                    openingAngle: .degrees(-90),
                    closingAngle: .degrees(270),
                    radius: 200,
                    hapticFeedback: true
                )
            }

            HStack(spacing: 6) {
                if cardState.showsRemainingDays {
                    Image(systemName: "calendar")
                        .themeFont(size: 12)
                    Text(LocalizedConstants.daysRemainingCount(remainingDays))
                        .themeFont(size: 12).fontWeight(.medium)
                        .contentTransition(.numericText())
                        .frame(maxWidth: .infinity, alignment: .leading)
                } else {
                    Spacer(minLength: 0)
                }

                if let badgeText = cardState.badgeText {
                    _statusBadge(
                        text: badgeText,
                        color: _badgeColor(for: challenge.state)
                    )
                }
            }
            .foregroundStyle(.gray)
            .padding(.leading, 2)
            .animation(.snappy, value: remainingDays)
        }
        .padding()
        .cardBackground()
        .overlay(alignment: .trailing) {
            Rectangle()
                .fill(Color.white.opacity(0.00001))
                .frame(width: 80)
                .onTapGesture { _ in
                    if cardState.showsCheckbox {
                        onToggleCompletion()
                    }
                }
        }
    }

    @ViewBuilder
    private func _statusBadge(text: String, color: Color) -> some View {
        Text(text)
            .themeFont(size: 10)
            .fontWeight(.medium)
            .foregroundStyle(color)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(color.opacity(0.12))
            .clipShape(Capsule())
    }

    private func _badgeColor(for state: ChallengeState) -> Color {
        switch state {
        case .pendingFailure:
            return .orange
        case .failed:
            return .red
        case .completed:
            return .green
        default:
            return .clear
        }
    }
}

@MainActor
private final class MockChallengesViewModel: ChallengesViewModelProtocol {
    func track(event: Shared.AnalyticsEvents) { }
    func hapticFeedback(_ style: Shared.HapticFeedback) { }
    
    var pageState: PageState = .ready
    var displayMode: DisplayMode = .today
    var isEarlyMorning: Bool = false
    var isSyncing: Bool = false
    var isRemoteSyncEnabled: Bool = false
    var challenges: [Challenge]
    
    private var _remainingDays: [UUID: Int]
    private var _completedChallenges: Set<UUID>
    private var _skippedDays: [UUID: Int]
    
    init(
        challenges: [Challenge],
        remainingDays: [UUID: Int],
        completedChallenges: Set<UUID>,
        skippedDays: [UUID: Int] = [:]
    ) {
        self.challenges = challenges
        self._remainingDays = remainingDays
        self._completedChallenges = completedChallenges
        self._skippedDays = skippedDays
    }
    
    func initialize(actions: ChallengesPageActionsProtocol, commitmentsActions: CommitmentsPageActionsProtocol) { }
    func initializeCommitmentsActions(_ actions: CommitmentsPageActionsProtocol) { }
    func setupDisplayMode() { }
    
    func switchModeTo(_ displayMode: DisplayMode) {
        self.displayMode = displayMode
    }
    
    func updateDisplayMode(_ mode: DisplayMode) {
        displayMode = mode
    }
    
    func reload() { }
    func refresh() async { }
    func loadLocalData() async { }
    func onNewChallengeCreated(_ challenge: Challenge) { }
    func onChallengeArchived(_ challengeId: UUID) { }
    func deleteChallenge(_ challengeId: UUID) { }
    func toggleChallengeCompletion(for challenge: Challenge) { }
    func isChallengeCompleted(_ challengeId: UUID) -> Bool {
        _completedChallenges.contains(challengeId)
    }

    func getRemainingDays(for challenge: Challenge) -> Int {
        _remainingDays[challenge.id] ?? 0
    }

    func cardState(for challenge: Challenge) -> ChallengeCardState {
        let badgeText: String?

        switch challenge.state {
        case .pendingFailure:
            let skipped = _skippedDays[challenge.id] ?? 1
            badgeText = LocalizedConstants.skippedDaysCount(skipped)
        case .failed:
            badgeText = LocalizedConstants.failed
        case .completed:
            badgeText = LocalizedConstants.completed
        case .pendingCompletion:
            badgeText = nil
        case .created:
            badgeText = nil
        }

        let showsCheckbox = challenge.state == .created || challenge.state == .pendingFailure || challenge.state == .pendingCompletion
        let showsRemainingDays = challenge.state != .completed && challenge.state != .failed

        return ChallengeCardState(
            badgeText: badgeText,
            showsCheckbox: showsCheckbox,
            showsRemainingDays: showsRemainingDays
        )
    }
    
    func reorderChallenges(from source: IndexSet, to destination: Int) { }
    func showChallengeDetails(_ challenge: Challenge) { }
    func showHome() { }
    
    static var allStates: MockChallengesViewModel {
        let createdChallenge = Challenge(
            id: UUID(),
            title: "First Day Challenge",
            description: "Start strong with a single action today",
            createdAt: Date(),
            order: 0,
            days: 10,
            state: .created
        )
        
        let pendingFailureChallenge = Challenge(
            id: UUID(),
            title: "7-Day Water Challenge",
            description: nil,
            createdAt: Calendar.current.date(byAdding: .day, value: -6, to: Date()) ?? Date(),
            order: 1,
            days: 7,
            state: .pendingFailure
        )
        
        let completedChallenge = Challenge(
            id: UUID(),
            title: "30-Day Fitness Challenge",
            description: "Complete daily workouts to build strength and endurance",
            createdAt: Calendar.current.date(byAdding: .day, value: -29, to: Date()) ?? Date(),
            order: 2,
            days: 30,
            state: .completed
        )
        
        let failedChallenge = Challenge(
            id: UUID(),
            title: "100 Days of Code",
            description: "Code for at least 1 hour every day for 100 days straight",
            createdAt: Calendar.current.date(byAdding: .day, value: -12, to: Date()) ?? Date(),
            order: 3,
            days: 100,
            state: .failed
        )
        
        let challenges = [
            createdChallenge,
            pendingFailureChallenge,
            completedChallenge,
            failedChallenge
        ]
        
        return MockChallengesViewModel(
            challenges: challenges,
            remainingDays: [
                createdChallenge.id: 10,
                pendingFailureChallenge.id: 3,
                completedChallenge.id: 0,
                failedChallenge.id: 88
            ],
            completedChallenges: [completedChallenge.id],
            skippedDays: [
                pendingFailureChallenge.id: 2
            ]
        )
    }
}
