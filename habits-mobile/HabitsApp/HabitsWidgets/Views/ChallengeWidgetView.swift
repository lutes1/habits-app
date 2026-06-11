//
//  ChallengeWidgetView.swift
//  HabitWidgetExtension
//

import SwiftUI
import WidgetKit
import CommonUI
import Shared

struct ChallengeWidgetView: View {
    let entry: ChallengeWidgetEntry
    @Environment(\.widgetFamily) var family

    var body: some View {
        Group {
            switch family {
            case .systemSmall:
                SmallChallengeWidgetView(entry: entry)
            case .systemMedium:
                MediumChallengeWidgetView(entry: entry)
            default:
                SmallChallengeWidgetView(entry: entry)
            }
        }
        .foregroundStyle(.textPrimary)
        .widgetURL(WidgetDeepLink.challenge(idString: entry.challengeId).url)
    }
}
