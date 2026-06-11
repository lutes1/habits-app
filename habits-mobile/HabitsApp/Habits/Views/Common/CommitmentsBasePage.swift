//
//  CommitmentsBasePage.swift
//  Habits
//
//  Created by Petru Lutenco on 03.12.2025.
//

import SwiftUI
import Core
import Shared
import Domain
import CommonUI

struct CommitmentsBasePage<Content: View, EmptyState: View, LeadingHeader: View, TrailingHeader: View>: View {
    let title: String
    let pageState: PageState
    let isEmpty: Bool
    @ViewBuilder let content: Content
    @ViewBuilder let emptyState: EmptyState
    @ViewBuilder let leadingHeader: LeadingHeader
    @ViewBuilder let trailingHeader: TrailingHeader
    
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        ZStack(alignment: .top) {
            PageContents(pageState: pageState, hideLoadingIndicator: true) {
                Group {
                    if isEmpty {
                        emptyState
                    } else {
                        content
                    }
                }
                .transition(.blurReplace)
                .zIndex(-1)
            }
            .ignoresSafeArea(.container, edges: .top)
            
            HStack(alignment: .center, spacing: 10) {
                leadingHeader
                
                Text(title)
                    .themeFont(size: 28)
                    .fontWeight(.bold)
                    .contentTransition(.numericText())
                
                Spacer()
                
                trailingHeader
            }
            .foregroundStyle(.primary)
            .padding()
            .variableBlurHeader()
        }
        .pageBackground()
        .variableBlurFooter()
        .ignoresSafeArea(edges: .bottom)
    }
}

extension CommitmentsBasePage where LeadingHeader == EmptyView, TrailingHeader == EmptyView {
    init(
        title: String,
        pageState: PageState,
        isEmpty: Bool,
        @ViewBuilder content: () -> Content,
        @ViewBuilder emptyState: () -> EmptyState
    ) {
        self.title = title
        self.pageState = pageState
        self.isEmpty = isEmpty
        self.content = content()
        self.emptyState = emptyState()
        self.leadingHeader = EmptyView()
        self.trailingHeader = EmptyView()
    }
}

extension CommitmentsBasePage where LeadingHeader == EmptyView {
    init(
        title: String,
        pageState: PageState,
        isEmpty: Bool,
        @ViewBuilder content: () -> Content,
        @ViewBuilder emptyState: () -> EmptyState,
        @ViewBuilder trailingHeader: () -> TrailingHeader
    ) {
        self.title = title
        self.pageState = pageState
        self.isEmpty = isEmpty
        self.content = content()
        self.emptyState = emptyState()
        self.leadingHeader = EmptyView()
        self.trailingHeader = trailingHeader()
    }
}

extension CommitmentsBasePage where TrailingHeader == EmptyView {
    init(
        title: String,
        pageState: PageState,
        isEmpty: Bool,
        @ViewBuilder content: () -> Content,
        @ViewBuilder emptyState: () -> EmptyState,
        @ViewBuilder leadingHeader: () -> LeadingHeader
    ) {
        self.title = title
        self.pageState = pageState
        self.isEmpty = isEmpty
        self.content = content()
        self.emptyState = emptyState()
        self.leadingHeader = leadingHeader()
        self.trailingHeader = EmptyView()
    }
}
