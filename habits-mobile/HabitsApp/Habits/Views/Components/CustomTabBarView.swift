import SwiftUI
import Core

/// Holds the currently selected tab so the custom tab bar (iOS < 26) can be
/// driven both by user taps and programmatically (e.g. widget deep links).
@MainActor
@Observable
final class TabBarSelectionModel {
    var selectedTab: AppTab = .habits
}

struct LiquidGlassUnavailableTabBarView: View {
    @Bindable var selection: TabBarSelectionModel

    let onAddButtonTapped: () -> Void
    let onTabChanged: (AppTab) -> Void

    var body: some View {
        HStack {
            SegmentedTabs(
                tabs: [AppTab.habits, AppTab.challenges],
                selectedTab: $selection.selectedTab
            )
            .frame(width: 260)
            .onChange(of: selection.selectedTab) {
                onTabChanged(selection.selectedTab)
            }

            Spacer()

            TabBarNewButton(onTap: onAddButtonTapped)
        }
        .padding()
    }
}

#Preview {
    VStack {
        Spacer()
        LiquidGlassUnavailableTabBarView(selection: TabBarSelectionModel()) { } onTabChanged: { _ in }
    }
}
