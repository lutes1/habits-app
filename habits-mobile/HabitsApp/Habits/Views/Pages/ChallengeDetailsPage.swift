//
//  ChallengeDetailsPage.swift
//  Habits
//
//  Created by AI on 03.12.2025.
//

import SwiftUI
import Core
import Domain
import Shared
import CommonUI

fileprivate enum Focus {
    case title
    case description
    case reward
}

struct ChallengeDetailsPage: View {
    @Environment(\.dismiss) private var _dismiss
    @State var viewModel: ChallengeDetailsViewModelProtocol
    @State private var _currentTitle: String = ""
    @State private var _currentDescription: String = ""
    @State private var _currentReward: String = ""
    @State private var _isRewardVisible = false
    @FocusState private var _focusedField: Focus?
    @State private var _showRestartDialog = false
    @State private var _showCheckAllPastDialog = false
    @State private var _showArchiveDialog = false
    @State private var _showRemoveRewardDialog = false
    @State private var _rewardUnlockTask: Task<Void, Never>?
    @Namespace private var _statisticNamespace
    private let _geometryEffectId = "statisticGeometryEffect"
    
    var body: some View {
        ZStack(alignment: .top) {
            ScrollView {
                PageContents(pageState: viewModel.pageState) {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 20) {
                            if viewModel.challenge.state == .completed && !viewModel.challenge.isArchived {
                                _completedChallengeBanner
                                    .transition(.blurReplace)
                            }

                            if viewModel.challenge.state == .failed && !viewModel.challenge.isArchived {
                                _failedChallengeCard
                                    .transition(.blurReplace)
                            }
                            
                            if viewModel.challenge.state == .pendingFailure && !viewModel.challenge.isArchived {
                                _pendingFailureCard
                                    .transition(.blurReplace)
                            }
                        
                            _statisticsView
                            
                            _rewardSection
                                .transition(.blurReplace)

                            _historyView
                        }
                        .padding(20)
                    }
                    .scrollBounceBehavior(.basedOnSize, axes: [.vertical])
                }
            }
            .animation(.snappy, value: viewModel.challenge.state)
            .animation(.snappy, value: viewModel.challenge.isArchived)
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
                .disabled(_isDoneDisabled)
                .themeFont(size: 14)
                .fontWeight(.medium)
                .foregroundStyle(_isDoneDisabled ? Color.gray : Color(.label))
            }
        }
        .onChange(of: _focusedField) { oldValue, newValue in
            guard newValue == nil, oldValue != nil else {
                return
            }
            
            _submitChanges()
        }
        .onAppear {
            _currentTitle = viewModel.challenge.title
            _currentDescription = viewModel.challenge.description ?? ""
            _currentReward = viewModel.challenge.reward ?? ""
            _isRewardVisible = _hasReward
        }
        .animation(.default, value: _focusedField)
        .pageBackground()
        .alert(LocalizedConstants.restartChallengePrompt, isPresented: $_showRestartDialog) {
            Button(LocalizedConstants.yes) {
                viewModel.restartChallenge()
            }
            Button(LocalizedConstants.cancel, role: .cancel) { }
        }
        .alert(LocalizedConstants.checkAllPastDaysPrompt, isPresented: $_showCheckAllPastDialog) {
            Button(LocalizedConstants.yes) {
                viewModel.completeAllPastDays()
            }
            Button(LocalizedConstants.cancel, role: .cancel) { }
        }
        .alert(LocalizedConstants.archiveChallengePrompt, isPresented: $_showArchiveDialog) {
            Button(LocalizedConstants.archive) {
                viewModel.archiveChallenge()
            }
            Button(LocalizedConstants.cancel, role: .cancel) { }
        }
        .alert(LocalizedConstants.removeRewardPrompt, isPresented: $_showRemoveRewardDialog) {
            Button(LocalizedConstants.yes) {
                _removeReward()
            }
            Button(LocalizedConstants.cancel, role: .cancel) { }
        }
    }
    
    private var _navigationBar: some View {
        HStack(spacing: 16) {
            if _focusedField == nil {
                Button {
                    _dismiss()
                } label: {
                    Image(systemName: "chevron.left")
                        .themeFont(size: 20)
                        .fontWeight(.medium)
                        .foregroundStyle(Color(.label))
                }
                .transition(.move(edge: .leading).combined(with: .blurReplace).combined(with: .opacity))
            }
            
            VStack(alignment: .leading, spacing: 4) {
                TextField("", text: $_currentTitle)
                    .focused($_focusedField, equals: .title)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .themeFont(size: 24)
                    .fontWeight(.bold)
                    .tint(Color(.label))
                    .disabled(viewModel.challenge.isArchived)
                
                if _focusedField != nil || !_currentDescription.isEmpty {
                    TextField("", text: $_currentDescription)
                        .focused($_focusedField, equals: .description)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .themeFont(size: 14)
                        .foregroundStyle(.gray)
                        .tint(Color(.label))
                        .disabled(viewModel.challenge.isArchived)
                        .background(alignment: .leading) {
                            if _currentDescription.isEmpty && _focusedField == .title {
                                Text(LocalizedConstants.addNotesPlaceholder)
                                    .themeFont(size: 14)
                                    .foregroundStyle(.gray.opacity(0.5))
                            }
                        }
                }
            }
            .contentTransition(.numericText())
        }
        .overlay(alignment: .leading) {
            if _focusedField == nil {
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
        .animation(.default, value: _focusedField)
        .variableBlurHeader()
    }
    
    private func _submitChanges() {
        if !_currentTitle.isEmpty {
            viewModel.updateChallenge(
                title: _currentTitle,
                description: _currentDescription,
                reward: _currentReward
            )
            _currentReward = _currentReward.trimmingCharacters(in: .whitespacesAndNewlines)
            _isRewardVisible = _hasReward
        } else {
            _currentTitle = viewModel.challenge.title
            _currentDescription = viewModel.challenge.description ?? ""
            _currentReward = viewModel.challenge.reward ?? ""
            _isRewardVisible = _hasReward
        }
        
        _focusedField = nil
    }
    
    private var _statisticsView: some View {
        VStack(spacing: 16) {
            Group {
                if viewModel.challenge.state == .completed {
                    StatCard(
                        title: LocalizedConstants.daysCompleted,
                        value: "\(viewModel.historyCompletedDays.count)",
                        icon: "checkmark.circle.fill"
                    )
                    .matchedGeometryEffect(id: _geometryEffectId, in: _statisticNamespace)
                } else {
                    StatCard(
                        title: LocalizedConstants.daysRemaining,
                        value: "\(viewModel.remainingDays)",
                        icon: "hourglass"
                    )
                    .contentTransition(.numericText())
                    .animation(.snappy, value: viewModel.remainingDays)
                    .matchedGeometryEffect(id: _geometryEffectId, in: _statisticNamespace)
                }
            }
            .contentTransition(.identity)
            
            StatCard(
                title: LocalizedConstants.startedOn,
                value: _startedDateText,
                icon: "calendar",
                valueStyle: .secondary
            )
            .contentTransition(.identity)
            
            if viewModel.challenge.isArchived {
                StatCard(
                    title: LocalizedConstants.archivedOn,
                    value: _archivedDateText,
                    icon: "archivebox",
                    valueStyle: .secondary
                )
                .contentTransition(.identity)
            }
        }
        .padding()
        .cardBackground()
        .contentTransition(.numericText())
        .contentTransition(.identity)
    }
    
    private var _hasReward: Bool {
        !_currentReward.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    private var _canEditReward: Bool {
        viewModel.canEditReward && !viewModel.challenge.isArchived
    }
    
    private var _hasPersistedReward: Bool {
        (viewModel.challenge.reward?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false)
    }
    
    private var _isDoneDisabled: Bool {
        _focusedField == .reward && _currentReward.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    @ViewBuilder
    private var _rewardSection: some View {
        if _isRewardVisible {
            if _canEditReward {
                VStack(alignment: .leading, spacing: 8) {
                    Text(viewModel.challenge.state == .completed ? LocalizedConstants.rewardUnlockedTitle : LocalizedConstants.reward)
                        .fontWeight(.regular)
                        .foregroundStyle(.gray)

                    TextField(LocalizedConstants.rewardPlaceholder, text: $_currentReward, axis: .vertical)
                        .fontWeight(.medium)
                        .focused($_focusedField, equals: .reward)
                        .lineLimit(1...3)
                        .submitLabel(.done)
                }
                .themeFont(size: 16)
                .padding()
                .cardBackground(isFocused: _focusedField == .reward)
                .onTapGesture {
                    _focusedField = .reward
                }
                .overlay(alignment: .topTrailing) {
                    Button {
                        if _hasPersistedReward {
                            _showRemoveRewardDialog = true
                        } else {
                            _removeReward()
                        }
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .resizable()
                            .frame(width: 16, height: 16)
                            .foregroundStyle(.gray)
                            .padding(15)
                    }
                }
                .transition(.blurReplace)
            } else if _hasReward {
                VStack(alignment: .leading, spacing: 12) {
                    Text(viewModel.challenge.state == .completed ? LocalizedConstants.rewardUnlockedTitle : LocalizedConstants.reward)
                        .themeFont(size: 16)
                        .fontWeight(.semibold)
                        .foregroundStyle(.textSecondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    Text(_currentReward.trimmingCharacters(in: .whitespacesAndNewlines))
                        .themeFont(size: 18)
                        .fontWeight(.bold)
                        .foregroundStyle(.textPrimary)
                }
                .padding()
                .cardBackground()
            }
        } else if _canEditReward {
            HStack {
                Spacer()
                Button(LocalizedConstants.addReward) {
                    withAnimation(.default) {
                        _isRewardVisible = true
                    }
                    _focusedField = .reward
                }
                .themeFont(size: 10)
                .fontWeight(.medium)
                .foregroundStyle(.white)
            }
            .padding(.horizontal)
            .transition(.blurReplace)
        }
    }
    
    private func _removeReward() {
        _currentReward = ""
        withAnimation(.default) {
            _isRewardVisible = false
        }
        if _focusedField != nil {
            _focusedField = nil
        } else {
            _submitChanges()
        }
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
                    firstEntryDate: viewModel.challenge.createdAt,
                    cellSize: cellSize,
                    spacing: spacing,
                    cellDisplayType: .dateAndStatus,
                    showWeekdaysHeader: true,
                    onDayTap: viewModel.challenge.isArchived ? nil : { day in
                        viewModel.toggleCompletion(for: day.date)
                    }
                )
                .frame(maxWidth: .infinity)
                .allowsHitTesting(!viewModel.challenge.isArchived && viewModel.challenge.state != .failed)
                .contentTransition(.identity)
            }
            .frame(height: _historyViewHeight)
        }
        .padding()
        .cardBackground()
        .opacity(viewModel.challenge.isArchived ? 0.6 : 1)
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
        return formatter.string(from: viewModel.challenge.updatedAt)
    }

    private var _startedDateText: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: viewModel.challenge.createdAt)
    }

    private var _historyViewHeight: CGFloat {
        let spacing: CGFloat = 8
        let cellSize: CGFloat = 40
        let headerHeight = cellSize * 0.7 + spacing
        return headerHeight + (cellSize * 5) + (spacing * 4)
    }
    
    private var _pendingFailureCard: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text(LocalizedConstants.pendingFailurePrompt)
                .themeFont(size: 16)
                .fontWeight(.bold)

            HStack(spacing: 12) {
                Button {
                    _showCheckAllPastDialog = true
                } label: {
                    Text(LocalizedConstants.checkAllPastDays)
                        .foregroundStyle(.green)
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .center)
                        .background {
                            Capsule()
                                .fill(.green.opacity(0.1))
                        }
                }
                .layoutPriority(1)

                Button {
                    _showRestartDialog = true
                }  label: {
                    Text(LocalizedConstants.restartChallengeAction)
                        .padding()
                        .foregroundStyle(.red)
                        .fixedSize()
                        .background {
                            Capsule()
                                .fill(.red.opacity(0.1))
                        }
                }
            }
        }
        .themeFont(size: 12)
        .fontWeight(.medium)
        .padding()
        .cardBackground()
        .foregroundStyle(.textPrimary)
    }
    
    private var _failedChallengeCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(LocalizedConstants.failedChallengeEncouragement)
                .themeFont(size: 16)
                .fontWeight(.bold)
            
            StatCard(
                title: LocalizedConstants.longestStreak,
                value: "\(viewModel.longestStreak)",
                icon: "flame.fill"
            )
            
            Button {
                _showRestartDialog = true
            } label: {
                Text(LocalizedConstants.restartChallenge)
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .center)
                    .foregroundStyle(.green)
                    .background {
                        Capsule()
                            .fill(.green.opacity(0.1))
                    }
            }

            Button {
                _showArchiveDialog = true
            } label: {
                Text(LocalizedConstants.archive)
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .center)
                    .foregroundStyle(.red)
                    .background {
                        Capsule()
                            .fill(.red.opacity(0.1))
                    }
            }
        }
        .themeFont(size: 12)
        .fontWeight(.medium)
        .padding()
        .cardBackground()
        .foregroundStyle(.textPrimary)
    }

    private var _completedChallengeBanner: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(LocalizedConstants.completedChallengeBannerTitle)
                .themeFont(size: 16)
                .fontWeight(.bold)

            HStack(spacing: 12) {
                Button {
                    viewModel.continueChallenge()
                } label: {
                    Text(LocalizedConstants.continueAction)
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .center)
                        .foregroundStyle(.green)
                        .background {
                            Capsule()
                                .fill(.green.opacity(0.1))
                        }
                }

                Button {
                    _showArchiveDialog = true
                } label: {
                    Text(LocalizedConstants.archive)
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .center)
                        .foregroundStyle(.red)
                        .background {
                            Capsule()
                                .fill(.red.opacity(0.1))
                        }
                }
            }
        }
        .themeFont(size: 12)
        .fontWeight(.medium)
        .padding()
        .cardBackground()
        .foregroundStyle(.textPrimary)
    }
}
