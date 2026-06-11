//
//  ReorderableList.swift
//  Habits
//
//  Created by AI on 03.12.2025.
//

import SwiftUI

struct ReorderableList<Data, RowContent>: View where Data: RandomAccessCollection, Data.Element: Identifiable, RowContent: View {
    let data: Data
    let rowContent: (Data.Element) -> RowContent
    let onMove: ((IndexSet, Int) -> Void)?
    let onArchive: ((Data.Element.ID) -> Void)?
    let onDelete: ((Data.Element.ID) -> Void)?
    let onRefresh: (() async -> Void)?
    
    init(
        _ data: Data,
        onMove: ((IndexSet, Int) -> Void)? = nil,
        onArchive: ((Data.Element.ID) -> Void)? = nil,
        onDelete: ((Data.Element.ID) -> Void)? = nil,
        onRefresh: (() async -> Void)? = nil,
        @ViewBuilder rowContent: @escaping (Data.Element) -> RowContent
    ) {
        self.data = data
        self.onMove = onMove
        self.onArchive = onArchive
        self.onDelete = onDelete
        self.onRefresh = onRefresh
        self.rowContent = rowContent
    }
    
    var body: some View {
        List {
            ForEach(data) { item in
                rowContent(item)
                    .listRowSeparator(.hidden)
                    .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                    .listRowBackground(Color.clear)
                    .swipeActions(allowsFullSwipe: false) {
                        Button {
                            withAnimation(.snappy) {
                                onDelete?(item.id)
                            }
                        } label: {
                            Label("", systemImage: "trash")
                        }
                        .tint(.red)
                    }
            }
            .onMove { source, destination in
                onMove?(source, destination)
            }
        }
        .listStyle(.plain)
        .scrollIndicators(.never)
        .scrollContentBackground(.hidden)
        .refreshable {
            await onRefresh?()
        }
    }
}
