//
//  HomePage.swift
//  Habits
//
//  Created by Codex on 03.12.2025.
//

import SwiftUI
import Core
import CommonUI
import Shared

struct HomePage: View {
    @State var viewModel: HomeViewModelProtocol
    
    var body: some View {
        CommitmentsBasePage(
            title: LocalizedConstants.homeTab,
            pageState: viewModel.pageState,
            isEmpty: viewModel.pages.isEmpty,
            content: {
                ScrollView {
                    VStack(spacing: 16) {
                        ForEach(viewModel.pages) { page in
                            Button {
                                viewModel.open(page)
                            } label: {
                                HomeMenuRow(title: page.title, subtitle: page.subtitle)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top, 8)
                    .padding(.bottom, 32)
                }
                .safeAreaPadding(.top, 120)
                .safeAreaPadding(.bottom, 100)
            },
            emptyState: {
                Text("No options yet")
                    .themeFont(size: 16)
                    .foregroundStyle(.gray)
                    .expanded()
            },
            leadingHeader: {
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
            }
        )
    }
}

private struct HomeMenuRow: View {
    let title: String
    let subtitle: String?
    
    var body: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .themeFont(size: 16)
                    .fontWeight(.medium)
                    .foregroundStyle(.primary)
                
                if let subtitle {
                    Text(subtitle)
                        .themeFont(size: 14)
                        .fontWeight(.medium)
                        .foregroundStyle(.gray)
                }
            }
            .frame(height: 34, alignment: .center)

            Image(systemName: "chevron.right")
                .themeFont(size: 12)
                .fontWeight(.semibold)
                .foregroundStyle(.gray)
        }
        .padding()
        .expanded()
        .cardBackground()
    }
}

#Preview("Home Page") {
    let viewModel = MockHomeViewModel()
    return HomePage(viewModel: viewModel)
}

@MainActor
private final class MockHomeViewModel: HomeViewModelProtocol {
    var pageState: PageState = .ready
    var pages: [HomePages] = HomePages.allCases
    
    func initialize(actions: HomePageActionsProtocol) { }
    func open(_ page: HomePages) { }
    func dismiss() { }
    func track(event: Shared.AnalyticsEvents) { }
    func hapticFeedback(_ style: Shared.HapticFeedback) { }
}
