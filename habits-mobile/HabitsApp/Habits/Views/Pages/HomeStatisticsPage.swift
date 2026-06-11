//
//  HomeStatisticsPage.swift
//  Habits
//
//  Created by Codex on 03.12.2025.
//

import SwiftUI
import Core
import CommonUI
import Shared

struct HomeStatisticsPage: View {
    @State var viewModel: HomeStatisticsViewModelProtocol
    
    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            _header(title: LocalizedConstants.homeStatistics)
            
            Text("Coming soon")
                .themeFont(size: 14)
                .foregroundStyle(.gray)
            
            Spacer()
        }
        .padding()
        .pageBackground()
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

#Preview("Home Statistics") {
    let viewModel = MockHomeStatisticsViewModel()
    return HomeStatisticsPage(viewModel: viewModel)
}

@MainActor
private final class MockHomeStatisticsViewModel: HomeStatisticsViewModelProtocol {
    var pageState: PageState = .ready
    func initialize(actions: HomeSubpageActionsProtocol) { }
    func dismiss() { }
    func track(event: Shared.AnalyticsEvents) { }
    func hapticFeedback(_ style: Shared.HapticFeedback) { }
}
