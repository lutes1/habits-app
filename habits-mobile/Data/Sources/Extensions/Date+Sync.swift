//
//  Date+Sync.swift
//  Data
//
//  Created by Claude Code on 19.11.2025.
//

import Foundation

extension Date {
    /// Format date as ISO 8601 with milliseconds in UTC
    /// Example: "2025-11-19T14:30:45.123Z"
    var iso8601WithMilliseconds: String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter.string(from: self)
    }

    /// Parse ISO 8601 string with milliseconds
    init?(iso8601WithMilliseconds string: String) {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        guard let date = formatter.date(from: string) else {
            return nil
        }
        self = date
    }

    /// Format date as YYYY-MM-DD
    /// Example: "2025-11-19"
    var yyyyMMdd: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.timeZone = TimeZone(identifier: "UTC")
        return formatter.string(from: self)
    }

    /// Parse YYYY-MM-DD string
    init?(yyyyMMdd string: String) {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.timeZone = TimeZone(identifier: "UTC")
        guard let date = formatter.date(from: string) else {
            return nil
        }
        self = date
    }
}
