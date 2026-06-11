import Foundation

@MainActor
public protocol EditHabitPageActionsProtocol {
    func showHabitDetailsForEditing(_ habitId: UUID)
}