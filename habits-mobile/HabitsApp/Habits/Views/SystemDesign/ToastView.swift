//
//  ToastView.swift
// Habits
//
//  Created by vadim josan on 09.02.2024.
//

import SwiftUI

struct ToastView: View {
    
    let image: UIImage
    let message: String
    
    var body: some View {
        HStack(alignment: .center, spacing: 16) {
            Image(uiImage: image)

            VStack(alignment: .leading) {
                Text(message)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .foregroundStyle(.primary)
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 40)
                .fill(Color(uiColor: .systemBackground))
        )
        .themeFont(size: 16)
        .fontWeight(.bold)
        .shadow(color: Color.primary.opacity(0.2), radius: 8)
        .padding(.horizontal, 16)
    }
}

#Preview {
    VStack {
        ToastView(
            image: UIImage(systemName: "checkmark.circle")!,
            message: "You've been invited! and simethng and simethng and simethng and simethng and simethng and simethng and simethng"
        )
        Spacer()
    }
    .background(.yellow)
}
