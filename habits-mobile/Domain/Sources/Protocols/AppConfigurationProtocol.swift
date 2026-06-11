import Foundation

public protocol AppConfigurationProtocol: Sendable {
    func isEnabled(_ feature: AppFeatures) -> Bool
}
