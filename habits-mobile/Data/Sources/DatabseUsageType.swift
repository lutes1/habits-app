import Foundation

enum DatabseUsageType {
    case marketing
    case production
    case inMemory

    var databseName: String {
        switch self {
        case .marketing:
            return "Habits_marketing"
        case .production, .inMemory:
            return "Habits"
        }
    }
}

func resolveDatabaseUsageType() -> DatabseUsageType {
    if ProcessInfo.processInfo.arguments.contains("-ui-test-in-memory") {
        return .inMemory
    }

    let bundleIdentifier = Bundle.main.bundleIdentifier ?? ""
    let isMarketingBuild = bundleIdentifier.hasSuffix(".marketing") || bundleIdentifier.hasSuffix("_marketing")

    return isMarketingBuild ? .marketing : .production
}
