//
//  ChallengeDefinitionCard.swift
//  Habits
//
//  Created by Petru Lutenco on 4/24/25.
//

import SwiftUI
import Core
import CommonUI

struct ChallengeDefinitionCard: View {
    @FocusState private var focus: Focus?
    @Binding var challenge: NewHabitChallenge
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 8) {
                TextField("30", value: $challenge.daysCount, format: .number)
                    .keyboardType(.numberPad)
                    .themeFont(size: 40)
                    .fontWeight(.black)
                    .focused($focus, equals: .days)
                
                VStack {
                    Spacer()
                    Text("days")
                        .themeFont(size: 16)
                        .foregroundStyle(.gray)
                }
            }
        }
        .padding()
        .background {
            _cardBackground(isFocused: focus != nil)
        }
        .contentShape(Rectangle())
        .onTapGesture {
            focus = .days
        }
        .onAppear {
            focus = .days
        }
    }
    
    private func _cardBackground(isFocused: Bool = false) -> some View {
        RoundedRectangle(cornerRadius: 16)
            .fill(Color.gray.opacity(isFocused ? 0.2 : 0.05))
    }
}

fileprivate enum Focus: Hashable {
    case days
}

#Preview {
    ChallengeDefinitionCard(
        challenge: .constant(NewHabitChallenge())
    )
    .padding()
}
