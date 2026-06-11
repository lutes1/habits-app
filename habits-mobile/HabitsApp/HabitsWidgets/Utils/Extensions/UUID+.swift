//
//  UUID+.swift
//  Habits
//
//  Created by Petru Lutenco on 10/12/25.
//

import Foundation

extension UUID {
    init?(uuidString: String?) {
        guard let uuidString = uuidString else {
            return nil
        }
        self.init(uuidString: uuidString)
    }
}
