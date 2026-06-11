//
//  SmallChallengeWidgetView.swift
//  HabitWidgetExtension
//

import SwiftUI
import Core
import WidgetKit
import AppIntents
import CommonUI
import ConfettiSwiftUI
import Domain

struct SmallChallengeWidgetView: View {
    let entry: ChallengeWidgetEntry
    let showTitle: Bool
    @State private var hasTriggeredConfetti = false

    init(entry: ChallengeWidgetEntry, showTitle: Bool = true) {
        self.entry = entry
        self.showTitle = showTitle
    }
    var body: some View {
        Group {
            if let challengeId = entry.challengeId {
                Button(intent: _toggleIntent(challengeId: challengeId)) {
                    VStack(spacing: 4) {
                        if showTitle, let title = entry.challengeTitle {
                            Text(title)
                                .themeFont(size: 12)
                                .fontWeight(.bold)
                                .minimumScaleFactor(0.5)
                                .lineLimit(2)
                                .fixedSize(horizontal: false, vertical: true)
                        }

                        if _shouldCelebrate {
                            VStack(spacing: 2) {
                                Text(LocalizedConstants.challengeCompletedTitle)
                                    .themeFont(size: 14)
                                    .fontWeight(.bold)
                                    .multilineTextAlignment(.center)
                                    .minimumScaleFactor(0.7)
                                    .lineLimit(2)

                                Text(LocalizedConstants.challengeCompletedSubtitle)
                                    .themeFont(size: 9)
                                    .fontWeight(.bold)
                                    .foregroundStyle(.textPrimary.opacity(0.4))
                            }
                            .frame(maxWidth: .infinity)
                        } else {
                            Text("\(entry.remainingDays)")
                                .themeFont(size: 100)
                                .fontWeight(.bold)
                                .minimumScaleFactor(0.9)
                                .contentTransition(.numericText())
                                .frame(height: 90)

                            HStack(spacing: 2) {
                                Text(entry.isCompletedToday ? LocalizedConstants.widgetDoneForToday : LocalizedConstants.widgetJustDoIt)
                                    .themeFont(size: 8).fontWeight(.bold)

                                if entry.isCompletedToday {
                                    Image(systemName: "checkmark")
                                        .themeFont(size: 8).fontWeight(.bold)
                                }
                            }
                            .foregroundStyle(.textPrimary.opacity(0.2))
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                .buttonStyle(.plain)
            } else {
                VStack(spacing: 4) {
                    Text(LocalizedConstants.widgetSelectChallenge)
                        .themeFont(size: 16)
                        .fontWeight(.bold)
                        .foregroundStyle(Color.gray.opacity(0.3))
                }
            }
        }
        .foregroundStyle(.textPrimary)
    }
    
    private var _shouldCelebrate: Bool {
        entry.challengeState == .completed
    }
    
    private func _toggleIntent(challengeId: String) -> ToggleChallengeCompletionIntent {
        let intent = ToggleChallengeCompletionIntent()
        intent.challengeId = challengeId
        return intent
    }
}
