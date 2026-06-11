import Foundation
import Core

enum AppTab: String, @MainActor TabItemProtocol {
    case habits
    case challenges
    
    var description: String {
        switch self {
        case .habits:
            return LocalizedConstants.habitsTab
        case .challenges:
            return LocalizedConstants.challengesTab
        }
    }
    
    var icon: String {
        switch self {
        case .habits:
            return "checkmark.circle.fill"
        case .challenges:
            return "flag.fill"
        }
    }
    
    var index: Int {
        switch self {
        case .habits:
            return 0
        case .challenges:
            return 1
        }
    }
}
