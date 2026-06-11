//
//  ToastProviderProtocol.swift
//  Core
//
//  Created by vadim josan on 21.11.2023.
//

import Foundation

@MainActor
public protocol ToastProviderProtocol {
    func showToast(message: String, duration: TimeInterval?)
    func showError(message: String)
    func showWarning(message: String)
}
