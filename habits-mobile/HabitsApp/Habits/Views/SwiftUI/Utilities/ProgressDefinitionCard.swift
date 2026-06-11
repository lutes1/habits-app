//
//  ProgressDefinitionCard.swift
//  Habits
//
//  Created by Petru Lutenco on 4/25/25.
//

import SwiftUI
import Core

struct ProgressDefinitionCard: View {
    @Binding var definition: NewHabitProgressDefinition
    @FocusState private var _focus: Focus?
    private let _titleMaxLength: Int = 20
    private var _isTitleValid: Bool {
        definition.title.isEmpty || definition.title.count <= _titleMaxLength
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 0) {
                TextField("What would you like to measure?", text: $definition.title)
                    .themeFont(size: 14).fontWeight(.medium)
                    .focused($_focus, equals: .name)
                    .onChange(of: definition.title) { _, _ in
                        definition.title =
                            definition.title
                                .prefix(_titleMaxLength)
                                .toString()
                    }
            }
            
            HStack {
                VStack(alignment: .leading) {
                    Text("Goal")
                        .themeFont(size: 12)
                        .foregroundStyle(.gray)
                    TextField("Daily target", value: $definition.goal, formatter: NumberFormatter())
                        .themeFont(size: 14).fontWeight(.medium)
                        .focused($_focus, equals: .goal)
                        .keyboardType(.numberPad)
                }
                .contentShape(Rectangle())
                .onTapGesture {
                    _focus = .goal
                }
                
                VStack(alignment: .leading) {
                    Text("Step")
                        .themeFont(size: 12)
                        .foregroundStyle(.gray)
                    
                    TextField("Progress increment", value: $definition.step, formatter: NumberFormatter())
                        .themeFont(size: 14).fontWeight(.medium)
                        .focused($_focus, equals: .step)
                        .keyboardType(.numberPad)
                }
                .contentShape(Rectangle())
                .onTapGesture {
                    _focus = .step
                }
            }
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") {
                        _focus = nil
                    }
                    .themeFont(size: 14).fontWeight(.medium)
                    .foregroundStyle(.primary)
                }
            }
        }
        .padding()
        .background {
            _cardBackground(isFocused: _focus != nil)
        }
        .contentShape(Rectangle())
        .onTapGesture {
            _focus = .name
        }
        .onAppear {
            _focus = .name
        }
    }
    
    private func _cardBackground(isFocused: Bool = false) -> some View {
        RoundedRectangle(cornerRadius: 16)
            .fill(Color.gray.opacity(isFocused ? 0.2 : 0.05))
    }
}

fileprivate enum Focus: Hashable {
    case name
    case step
    case goal
}
