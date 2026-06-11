import Foundation

public struct CompletionTime: Identifiable, Sendable {
    public let id = UUID()
    public let interval: Int // 0-7 representing 3-hour intervals
    public let count: Int
    
    public var intervalLabel: String {
        let startHour = interval * 3
        let endHour = startHour + 3
        return String(format: "%02d-%02d", startHour, endHour)
    }
    
    public init(interval: Int, count: Int) {
        self.interval = interval
        self.count = count
    }
}
