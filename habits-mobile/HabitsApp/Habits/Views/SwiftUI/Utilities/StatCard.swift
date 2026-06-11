//
//  StatCard.swift
//  Habits
//
//  Created by Petru Lutenco on 4/25/25.
//

import SwiftUI
import CommonUI

struct StatCard: View {
    enum ValueStyle {
        case prominent
        case secondary
    }

    let title: String
    let value: String
    let icon: String
    var unit: String? = nil
    var valueStyle: ValueStyle = .prominent
    
    var body: some View {
        HStack {
            HStack {
                Image(systemName: icon)
                    .themeFont(size: 26)
                    .fontWeight(.medium)
                    .frame(width: 30, alignment: .center)
                
                Text(title)
                    .themeFont(size: 14)
                    .foregroundStyle(.gray)
            }

            Spacer()

            HStack(alignment: .firstTextBaseline, spacing: 1) {
                Text(value)
                    .themeFont(size: valueStyle == .prominent ? 30 : 14)
                    .fontWeight(valueStyle == .prominent ? .bold : .regular)
                    .foregroundStyle(valueStyle == .prominent ? Color.primary : Color.gray)
                
                if let unit {
                    Text(unit)
                        .themeFont(size: valueStyle == .prominent ? 14 : 14)
                        .fontWeight(valueStyle == .prominent ? .bold : .regular)
                        .foregroundStyle(valueStyle == .prominent ? Color.primary : Color.gray)
                }
            }
        }
        .foregroundStyle(.primary)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
