//
//  PageContents.swift
// Habits
//
//  Created by Petru Lutenco on 30.01.2024.
//

import SwiftUI
import Core

enum ProgressPosition {
    case center
    case top(margin: Double = 0)
}

struct PageContents<TContent: View>: View {
    let pageState: PageState
    var bgColor: Color = .clear
    var cornerRadius: CGFloat = 0
    var progressPosition: ProgressPosition = .center
    var hideLoadingIndicator = false
    
    @ViewBuilder
    let builder: () -> TContent
    
    var onRefresh: (() -> Void)? = nil
    
    var body: some View {
        switch pageState {
        case .ready:
            builder()
        case .loading:
            RoundedRectangle(cornerRadius: cornerRadius)
                .fill(bgColor)
                .overlay {
                    if hideLoadingIndicator {
                        EmptyView()
                    } else {
                        switch progressPosition {
                            case .center:
                                ProgressView()
                            case .top(let margin):
                                VStack {
                                    ProgressView()
                                        .padding(.top, margin)
                                    
                                    Spacer()
                                }
                        }
                    }
                }
                .expanded()
                
        case .error(let error):
                RoundedRectangle(cornerRadius: cornerRadius)
                .fill(bgColor)
                .overlay {
                    HStack {
                        if onRefresh != nil {
                            Button {
                                onRefresh?()
                            } label: {
                                Image(systemName: "arrow.clockwise")
                            }
                        }
                        
                        Text(error)
                            .multilineTextAlignment(.center)
                            .lineLimit(5)
                    }
                    .padding(.horizontal, 20)
                }
                .expanded()
        }
    }
}
