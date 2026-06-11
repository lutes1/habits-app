//
//  ChallengeDurationUnit.swift
//  Core
//
//  Created by AI on 07.02.2026.
//

public enum ChallengeDurationUnit: Hashable {
    case days
    case months

    public var label: String {
        switch self {
        case .days:
            return LocalizedConstants.days
        case .months:
            return LocalizedConstants.months
        }
    }
}
