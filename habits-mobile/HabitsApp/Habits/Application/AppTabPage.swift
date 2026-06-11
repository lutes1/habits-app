//
//  AppTabPage.swift
//  Habits
//
//  Created by Petru Lutenco on 01.12.2025.
//

import UIKit

struct AppTabPage {
    let viewController: UIViewController
    let icon: UIImage
    let selectedIcon: UIImage?
    let title: String
    let isHomePage: Bool

    init(
        viewController: UIViewController,
        icon: UIImage,
        selectedIcon: UIImage? = nil,
        title: String,
        isHomePage: Bool = false
    ) {
        self.viewController = viewController
        self.icon = icon
        self.selectedIcon = selectedIcon
        self.title = title
        self.isHomePage = isHomePage
    }
}
