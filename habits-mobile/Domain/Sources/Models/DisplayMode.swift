//
//  DisplayMode.swift
//  Domain
//
//  Created by Petru Lutenco on 5/2/25.
//

import Foundation

public enum DisplayMode: String, Hashable, CaseIterable, Identifiable, Codable {
    case yesterday
    case today

    public var id: Self {
        self
    }
}
