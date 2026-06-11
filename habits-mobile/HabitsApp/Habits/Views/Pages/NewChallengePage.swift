//
//  NewChallengePage.swift
//  Habits
//
//  Created by AI on 01.12.2025.
//

import SwiftUI
import Core
import Shared
import Domain

struct NewChallengePage: View {
    @State var viewModel: NewChallengeViewModelProtocol
    @FocusState private var _focus: NewChallengePageFocus?

    var body: some View {
        ZStack(alignment: .top) {
            ScrollView {
                VStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(LocalizedConstants.name)
                            .foregroundStyle(.gray)
                            .themeFont(size: 16)
                        
                        TextField(LocalizedConstants.whatChallengePlaceholder, text: $viewModel.title)
                            .themeFont(size: 16).fontWeight(.medium)
                            .frame(height: 20)
                            .focused($_focus, equals: .title)
                            .onSubmit {
                                if viewModel.isValid {
                                    _saveChallenge()
                                }
                            }
                    }
                    .padding()
                    .cardBackground(isFocused: _focus == .title)
                    .onTapGesture {
                        _focus = .title
                    }
                    
                    if viewModel.hasNotes {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(LocalizedConstants.notes)
                                .fontWeight(.regular)
                                .foregroundStyle(.gray)
                            TextField(LocalizedConstants.motivationHelper, text: $viewModel.description)
                                .fontWeight(.medium)
                                .focused($_focus, equals: .description)
                                .onSubmit {
                                    if viewModel.isValid {
                                        _saveChallenge()
                                    }
                                }
                        }
                        .themeFont(size: 16)
                        .padding()
                        .cardBackground(isFocused: _focus == .description)
                        .onTapGesture {
                            _focus = .description
                        }
                        .overlay(alignment: .topTrailing) {
                            Button {
                                viewModel.hasNotes = false
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .resizable()
                                    .frame(width: 16, height: 16)
                                    .foregroundStyle(.gray)
                                    .padding(15)
                            }
                        }
                        .transition(.blurReplace)
                    } else {
                        HStack {
                            Spacer()
                            Button(LocalizedConstants.addNotes) {
                                viewModel.hasNotes = true
                            }
                            .themeFont(size: 10).fontWeight(.medium)
                        }
                        .padding(.horizontal)
                        .transition(.blurReplace)
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text(LocalizedConstants.reward)
                            .fontWeight(.regular)
                            .foregroundStyle(.gray)
                        
                        TextField(LocalizedConstants.rewardPlaceholder, text: $viewModel.reward)
                            .fontWeight(.medium)
                            .focused($_focus, equals: .reward)
                            .onSubmit {
                                if viewModel.isValid {
                                    _saveChallenge()
                                }
                            }
                    }
                    .themeFont(size: 16)
                    .padding()
                    .cardBackground(isFocused: _focus == .reward)
                    .onTapGesture {
                        _focus = .reward
                    }
                    
                    _challengeDefinitionInput()
                        .themeFont(size: 16)
                        .padding(.top)
                    
                    Spacer()
                }
                .padding(20)
                .textFieldStyle(PlainTextFieldStyle())
                .submitLabel(.done)
            }
                .scrollIndicators(.never)
                .safeAreaPadding(.top, 60)
            
            _header
        }
        .animation(.default, value: _focus)
        .animation(.default, value: viewModel.hasNotes)
        .foregroundStyle(.primary)
        .tint(.primary)
        .onAppear {
            _focus = .title
        }
        .onChange(of: _focus) { oldValue, newValue in
            viewModel.updateDaysFocus(wasFocused: oldValue == .days, isFocused: newValue == .days)
        }
        .ignoresSafeArea()
        .pageBackground()
        .ignoresSafeArea(.keyboard)
    }
    
    private var _header: some View {
        HStack(spacing: 20) {
            Text(viewModel.headerTitle)
                .themeFont(size: 28)
                .fontWeight(.bold)
            
            Spacer()
            
            Button(viewModel.actionTitle) {
                _saveChallenge()
            }
            .disabled(!viewModel.isValid)
            .themeFont(size: 16).fontWeight(.medium)
            .foregroundStyle(viewModel.isValid ? .primary : Color.gray)
            .animation(.default, value: viewModel.isValid)
        }
        .foregroundStyle(.primary)
        .padding(20)
        .padding(.trailing)
        .variableBlurHeader()
    }

    private func _challengeDefinitionInput() -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .lastTextBaseline, spacing: 8) {
                TextField(viewModel.challengeDurationUnit == .days ? "days" : "months", text: $viewModel.durationValueText)
                    .keyboardType(.numberPad)
                    .themeFont(size: 50)
                    .fontWeight(.black)
                    .focused($_focus, equals: .days)
                    .onChange(of: viewModel.durationValueText) { _, newValue in
                        viewModel.updateDurationValueText(newValue)
                    }
                
                Menu {
                    Button(LocalizedConstants.days.capitalized) {
                        viewModel.challengeDurationUnit = .days
                    }
                    Button(LocalizedConstants.months.capitalized) {
                        viewModel.challengeDurationUnit = .months
                    }
                } label: {
                    HStack(spacing: 4) {
                        Text(viewModel.challengeDurationUnit.label)
                        Image(systemName: "chevron.down")
                    }
                    .themeFont(size: 16)
                    .foregroundStyle(.gray)
                    .lineLimit(1)
                    .frame(width: 80, alignment: .trailing)
                }
            }
            .padding()
            .cardBackground(isFocused: _focus == .days)
            .contentShape(Rectangle())
            .onTapGesture {
                _focus = .days
            }
            .animation(.snappy, value: viewModel.challengeDurationUnit)
            
            if viewModel.showDaysRangeError {
                Text(viewModel.daysRangeErrorMessage)
                    .themeFont(size: 10)
                    .foregroundStyle(.red)
                    .bold()
                    .transition(.blurReplace)
                    .padding(.leading)
                    .padding(.top, 8)
            }
        }
        .animation(.snappy, value: viewModel.showDaysRangeError)
    }

    private func _saveChallenge() {
        viewModel.save()
    }
}

fileprivate enum NewChallengePageFocus: Hashable {
    case title
    case description
    case reward
    case days
}
