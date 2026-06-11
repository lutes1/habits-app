//
//  HabitItem.swift
//  Habits
//
//  Created by Petru Lutenco on 12/4/25.
//

import Domain
import SwiftUI
import CommonUI

struct HabitItem: View {
    let isCompleted: Bool
    let habit: Habit
    let toggleCompletion: (Habit) -> Void
    
    var body: some View {
        return HStack(spacing: 16) {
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
            
            CompletionIndicatorView(toggled: isCompleted)
        }
        .padding()
        .expanded()
        .cardBackground()
        .animation(.snappy(duration: 0.15), value: isCompleted)
        .overlay(alignment: .trailing) {
            Rectangle()
                .fill(Color.white.opacity(0.00001))
                .frame(width: 80)
                .onTapGesture { _ in
                    toggleCompletion(habit)
                }
        }
    }
}

#Preview {
    VStack {
        HabitItem(isCompleted: false, habit: .init(id: UUID(), title: "This is a habit"), toggleCompletion: { _ in })
            .frame(height: 50)
            .padding()
        
        HabitItem(isCompleted: false, habit: .init(id: UUID(), title: "This is a second habit"), toggleCompletion: { _ in })
            .frame(height: 50)
            .padding()
        
        HabitItem(isCompleted: false, habit: .init(id: UUID(), title: "This is a long habit"), toggleCompletion: { _ in })
            .frame(height: 50)
            .padding()
        
        HabitItem(isCompleted: false, habit: .init(id: UUID(), title: "This is a pretty habit"), toggleCompletion: { _ in })
            .frame(height: 50)
            .padding()
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color.Neumorphic.main)
}
