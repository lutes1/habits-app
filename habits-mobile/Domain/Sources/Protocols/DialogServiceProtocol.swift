//
//  DialogServiceProtocol.swift
//  Domain
//
//  Created by Petru Lutenco on 07.12.2023.
//

import Foundation

@MainActor
public protocol DialogServiceProtocol {
    func showAlert(title: String, message: String, confirmTitle: String) async
    func showAlertWithDistructiveConfirmation(title: String, message: String, confirmTitle: String, dismissTitle: String) async -> Bool
    func showAlertWithConfirmation(title: String, message: String, confirmTitle: String, dismissTitle: String) async -> Bool
    func showAlertForSelectPhoto(onSelectCamera: @escaping () -> Void, onSelectGallery: @escaping () -> Void)
    func showAlertWithDissmisOnTop(title: String, message: String, options: [String], dismissTitle: String) async -> Int?
}
