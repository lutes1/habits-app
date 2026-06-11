//
//  ViewModelMock.swift
//  Core
//
//  Created by vadim josan on 02.04.2025.
//

import Shared

class ViewModelMock: ViewModelProtocol {
    func hapticFeedback(_ style: Shared.HapticFeedback) { }
    var pageState: PageState = .ready
    func track(event: AnalyticsEvents) { }
}
