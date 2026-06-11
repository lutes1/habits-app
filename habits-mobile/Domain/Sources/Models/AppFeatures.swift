import Foundation

public enum AppFeatures: String, Sendable, CaseIterable {
    case remoteSync
    case watchSync
}

struct AppConfiguration: AppConfigurationProtocol {
    let enabledFeatures: Set<AppFeatures>

    init(enabledFeatures: Set<AppFeatures>) {
        self.enabledFeatures = enabledFeatures
    }
    
    func isEnabled(_ feature: AppFeatures) -> Bool {
        enabledFeatures.contains(feature)
    }
}
