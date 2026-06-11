//
//  AppTabBarController.swift
//  Habits
//
//  Created by Petru Lutenco on 01.12.2025.
//

import UIKit
import SwiftUI

class AppTabBarController: UITabBarController {
    override func viewDidLoad() {
        super.viewDidLoad()
        registerForTraitChanges([UITraitUserInterfaceStyle.self], handler: { (self: Self, previousTraitCollection: UITraitCollection) in
            self._setTintColor()
        })
        
        _setTintColor()
    }
    
    func selectTab<Page: View>(ofType type: Page.Type) {
        if let index = children.firstIndex(where: { $0 is GenericSUIViewController<Page> }) {
            selectedIndex = index
        }
    }

    func viewController<Page: View>(for type: Page.Type) -> GenericSUIViewController<Page>? {
        children.first { $0 is GenericSUIViewController<Page> } as? GenericSUIViewController<Page>
    }
    
    private func _setTintColor() {
        if traitCollection.userInterfaceStyle == .light {
            tabBar.tintColor = .black
        } else {
            tabBar.tintColor = .white
        }
    }
}
