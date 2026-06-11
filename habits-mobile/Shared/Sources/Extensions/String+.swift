//
//  String+.swift
//  Shared
//
//  Created by Petru Lutenco on 4/25/25.
//

import Foundation

public extension String {
    func onlyNumbers() -> String {
        components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
    }
}
