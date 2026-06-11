//
//  WatchConnectivityService.swift
//  Data
//

import Foundation
import Domain
import Shared
import Combine

#if canImport(WatchConnectivity)
import WatchConnectivity
#endif

#if canImport(WatchConnectivity)
@MainActor
final class WatchConnectivityService: NSObject, WatchConnectivityServiceProtocol {
    private var session: WCSession?
    
    private let _watchCompletionSubject = PassthroughSubject<HabitCompletion, Never>()
    private let _messageSubject = PassthroughSubject<[String: Any], Never>()
    
    var watchCompletionPublisher: AnyPublisher<HabitCompletion, Never> {
        _watchCompletionSubject.eraseToAnyPublisher()
    }
    
    var messagePublisher: AnyPublisher<[String: Any], Never> {
        _messageSubject.eraseToAnyPublisher()
    }

    override init() {
        super.init()
        if WCSession.isSupported() {
            session = WCSession.default
            session?.delegate = self
        }
    }

    func activate() {
        session?.activate()
    }

    func syncHabits(_ habits: [Habit]) {
        guard let session = session, session.isReachable else { return }

        let habitsData = habits.map { habit -> [String: Any] in
            var data: [String: Any] = [
                "id": habit.id.uuidString,
                "title": habit.title,
                "order": habit.order
            ]

            if let description = habit.description {
                data["description"] = description
            }

            return data
        }

        let message: [String: Any] = [
            "type": WatchSyncMessage.habitsUpdated.rawValue,
            "habits": habitsData
        ]

        session.sendMessage(message, replyHandler: nil)
    }

    func syncCompletion(habitId: UUID, completionId: UUID?, date: Date) {
        // Deprecated - keeping for backward compatibility
        // New code should use syncCompletion(_ completion:) instead
        guard let session = session, session.isReachable else { return }

        let message: [String: Any] = [
            "type": WatchSyncMessage.completionToggled.rawValue,
            "habitId": habitId.uuidString,
            "date": date.timeIntervalSince1970,
            "isCompleted": completionId == nil, // nil means adding, non-nil means removing
            "updatedAt": Date().timeIntervalSince1970
        ]

        session.sendMessage(message, replyHandler: nil)
    }

    func syncCompletion(_ completion: HabitCompletion) {
        guard let session = session, session.isReachable else { return }

        let message: [String: Any] = [
            "type": WatchSyncMessage.completionToggled.rawValue,
            "habitId": completion.habitId.uuidString,
            "date": completion.date.timeIntervalSince1970,
            "isCompleted": completion.isCompleted,
            "updatedAt": completion.updatedAt.timeIntervalSince1970
        ]

        session.sendMessage(message, replyHandler: nil)
    }

    func syncDisplayMode(_ mode: String) {
        guard let session = session, session.isReachable else { return }

        let message: [String: Any] = [
            "type": WatchSyncMessage.displayModeChanged.rawValue,
            "mode": mode
        ]

        session.sendMessage(message, replyHandler: nil)
    }

    func requestFullSync() {
        guard let session = session, session.isReachable else { return }

        let message: [String: Any] = [
            "type": WatchSyncMessage.requestFullSync.rawValue
        ]

        session.sendMessage(message, replyHandler: nil)
    }

    func syncCompletions(_ completions: [HabitCompletion], for date: Date, displayMode: String?) {
        guard let session = session, session.isReachable else { return }

        let completionsData = completions.map { completion -> [String: Any] in
            [
                "id": completion.id.uuidString,
                "habitId": completion.habitId.uuidString,
                "date": completion.date.timeIntervalSince1970,
                "isCompleted": completion.isCompleted,
                "updatedAt": completion.updatedAt.timeIntervalSince1970
            ]
        }

        var message: [String: Any] = [
            "type": WatchSyncMessage.syncCompletions.rawValue,
            "completions": completionsData,
            "targetDate": date.timeIntervalSince1970
        ]

        if let displayMode = displayMode {
            message["displayMode"] = displayMode
        }

        session.sendMessage(message, replyHandler: nil)
    }

    func deleteHabit(habitId: UUID) {
        guard let session = session, session.isReachable else { return }

        let message: [String: Any] = [
            "type": WatchSyncMessage.habitDeleted.rawValue,
            "habitId": habitId.uuidString
        ]

        session.sendMessage(message, replyHandler: nil)
    }
    
    func sendMessage(_ message: [String: Any]) {
        guard let session = session, session.isReachable else { return }
        session.sendMessage(message, replyHandler: nil)
    }
}

extension WatchConnectivityService: WCSessionDelegate {
    nonisolated func session(
        _ session: WCSession,
        activationDidCompleteWith activationState: WCSessionActivationState,
        error: Error?
    ) {
        if let error = error {
            print("WatchConnectivity activation failed: \(error.localizedDescription)")
        }
    }

    #if os(iOS)
    nonisolated func sessionDidBecomeInactive(_ session: WCSession) {
        print("WatchConnectivity session became inactive")
    }

    nonisolated func sessionDidDeactivate(_ session: WCSession) {
        print("WatchConnectivity session deactivated")
        session.activate()
    }
    #endif

    nonisolated func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
        Task { @MainActor [weak self] in
            guard let type = message["type"] as? String else { return }
            
            // Maintain backward compatibility for watch completion sync
            if type == WatchSyncMessage.watchCompletionSync.rawValue {
                self?.handleWatchCompletionSync(message)
            }
            
            // Route all messages to the publisher
            self?._messageSubject.send(message)
        }
    }

    @MainActor
    private func handleWatchCompletionSync(_ message: [String: Any]) {
        guard let habitIdString = message["habitId"] as? String,
              let habitId = UUID(uuidString: habitIdString),
              let dateInterval = message["date"] as? TimeInterval,
              let isCompleted = message["isCompleted"] as? Bool,
              let updatedAtInterval = message["updatedAt"] as? TimeInterval else {
            return
        }

        let date = Date(timeIntervalSince1970: dateInterval)
        let updatedAt = Date(timeIntervalSince1970: updatedAtInterval)

        let completion = HabitCompletion(
            id: UUID(),
            habitId: habitId,
            date: date,
            isCompleted: isCompleted,
            updatedAt: updatedAt
        )

        _watchCompletionSubject.send(completion)
    }
}
#else
@MainActor
final class WatchConnectivityService: WatchConnectivityServiceProtocol {
    private let _watchCompletionSubject = PassthroughSubject<HabitCompletion, Never>()
    private let _messageSubject = PassthroughSubject<[String: Any], Never>()

    var watchCompletionPublisher: AnyPublisher<HabitCompletion, Never> {
        _watchCompletionSubject.eraseToAnyPublisher()
    }

    var messagePublisher: AnyPublisher<[String: Any], Never> {
        _messageSubject.eraseToAnyPublisher()
    }

    func activate() {}
    func syncHabits(_ habits: [Habit]) {}
    func syncCompletion(habitId: UUID, completionId: UUID?, date: Date) {}
    func syncCompletion(_ completion: HabitCompletion) {}
    func syncDisplayMode(_ mode: String) {}
    func requestFullSync() {}
    func syncCompletions(_ completions: [HabitCompletion], for date: Date, displayMode: String?) {}
    func deleteHabit(habitId: UUID) {}
    func sendMessage(_ message: [String: Any]) {}
}
#endif
