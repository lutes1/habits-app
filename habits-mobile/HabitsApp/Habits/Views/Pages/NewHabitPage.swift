//
//  NewHabitPage.swift
//  Habits
//
//  Created by AI on 22.04.2025.
//

import SwiftUI
import Core
import Shared
import Domain

struct NewHabitPage: View {
    @State var viewModel: NewHabitViewModelProtocol
    @FocusState private var _focus: NewHabitPageFocus?

    var body: some View {
        ZStack(alignment: .top) {
            ScrollView {
                VStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(LocalizedConstants.name)
                            .themeFont(size: 16)
                            .foregroundStyle(.gray)
                        
                        TextField(LocalizedConstants.whatHabitPlaceholder, text: $viewModel.title)
                            .focused($_focus, equals: .title)
                            .themeFont(size: 16).fontWeight(.medium)
                            .onSubmit {
                                if viewModel.isValid {
                                    viewModel.save()
                                }
                            }
                    }
                    .padding()
                    .cardBackground(isFocused: _focus == .title)
                    .onTapGesture {
                        _focus = .title
                    }
                    .ignoresSafeArea()
                    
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
                                        viewModel.save()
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
                        Text(LocalizedConstants.activeDays)
                            .fontWeight(.regular)
                            .foregroundStyle(.gray)
                        WeekDaySelector(selectedDays: $viewModel.activeDays)
                    }
                    .themeFont(size: 16)
                    .padding()
                    .cardBackground()
                    
                    Spacer()
                }
                .padding(20)
                .textFieldStyle(PlainTextFieldStyle())
                .submitLabel(.done)
            }
            .scrollIndicators(.never)
            .safeAreaPadding(.top, 60)
            
            _header
                .variableBlurHeader()
        }
        .animation(.default, value: _focus)
        .animation(.default, value: viewModel.hasNotes)
        .foregroundStyle(.primary)
        .tint(.primary)
        .onAppear {
            _focus = .title
        }
        .pageBackground()
    }
    
    private var _header: some View {
        HStack(spacing: 20) {
            Text(LocalizedConstants.newHabit)
                .themeFont(size: 28)
                .fontWeight(.bold)
            
            Spacer()
            
            Button(LocalizedConstants.save) {
                viewModel.save()
            }
            .disabled(!viewModel.isValid)
            .themeFont(size: 16).fontWeight(.medium)
            .foregroundStyle(viewModel.isValid ? .primary : Color.gray)
            .animation(.default, value: viewModel.isValid)
        }
        .foregroundStyle(.primary)
        .padding(20)
        .padding(.trailing)
    }
}

fileprivate enum NewHabitPageFocus: Hashable {
    case title
    case description
}

#Preview {
    NewHabitPage(
        viewModel: NewHabitViewModelPreview()
    )
}

@Observable
class NewHabitViewModelPreview: NewHabitViewModelProtocol {
    var pageState: Core.PageState = .ready
    func track(event: Shared.AnalyticsEvents) { }
    
    var title: String = ""
    var description: String = ""
    var isValid: Bool = true
    var hasNotes = false
    var activeDays: [Weekday] = Weekday.allCases
    
    func initialize(actions: NewHabitPageActionsProtocol) { }
    func cancel() { }
    func save() { }
    func hapticFeedback(_ style: Shared.HapticFeedback) {
    }
}
