//
//  ToastProvider.swift
// Habits
//
//  Created by vadim josan on 21.11.2023.
//

import Foundation
import Core
import UIKit
import os
import SwiftUI
import Shared

@MainActor
class ToastProvider: ToastProviderProtocol {
    
    private let _logger: AppLoggerProtocol
    
    init(logger: AppLoggerProtocol) {
        _logger = logger
    }
    
    func showToast(message: String, duration: TimeInterval? = nil) {
        _showToast(image: UIImage(systemName: "checkmark.circle")!, gradientColor: .green, title: "Success!", message: message, duration: duration)
    }

    func showError(message: String) {
        _showToast(image: UIImage(systemName: "exclamationmark.triangle")!, gradientColor: .red, title: "Error!", message: message, duration: nil)
    }

    func showWarning(message: String) {
        _showToast(image: UIImage(systemName: "exclamationmark.circle")!, gradientColor: .orange, title: "Warning!", message: message, duration: nil)
    }

    private func _showToast(image: UIImage, gradientColor: UIColor, title: String, message: String, duration: TimeInterval?) {
        let rootNavController = try? UIApplication.shared.rootController as? UINavigationController
        guard let topViewController = rootNavController?.topViewController else {
            _logger.error("TopViewController not found at show toast message")
            return
        }
        
        let view = ToastViewUIKitView(
            image: image,
            gradientColor: gradientColor,
            title: title,
            message: message
        )
        
        view.translatesAutoresizingMaskIntoConstraints = false
        view.alpha = 0
        topViewController.view.addSubview(view)
        
        NSLayoutConstraint.activate([
            view.bottomAnchor.constraint(equalTo: topViewController.view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
            view.leadingAnchor.constraint(equalTo: topViewController.view.safeAreaLayoutGuide.leadingAnchor),
            view.trailingAnchor.constraint(equalTo: topViewController.view.safeAreaLayoutGuide.trailingAnchor)
        ])
        
        let displayDuration = duration ?? 1.5

        UIView.animate(withDuration: 0.5, delay: 0.0, options: .curveEaseOut, animations: {
            view.alpha = 1.0
        }, completion: { _ in
            UIView.animate(withDuration: 0.5, delay: displayDuration, options: .curveEaseIn, animations: {
                view.alpha = 0.0
            }, completion: {_ in
                view.removeFromSuperview()
            })
        })
    }
}
