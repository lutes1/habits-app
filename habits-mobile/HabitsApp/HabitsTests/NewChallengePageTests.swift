import XCTest
import SwiftUI
import ViewInspector
@testable import Habits
@testable import Core
import Domain
import Shared

@MainActor
final class NewChallengePageTests: XCTestCase {
    func testHeaderRendersAndSaveDisabledWhenInvalid() throws {
        let (sut, viewModel, _) = makeSUT()
        viewModel.title = ""

        let headerText = try sut.inspect().find(text: LocalizedConstants.newChallenge).string()
        XCTAssertEqual(headerText, LocalizedConstants.newChallenge)

        let saveButton = try sut.inspect().find(button: LocalizedConstants.save)
        XCTAssertTrue(saveButton.isDisabled())
    }

    func testSaveButtonEnabledWhenValid() throws {
        let (sut, viewModel, _) = makeSUT()
        viewModel.title = "Run 5k"
        viewModel.durationValueText = "7"

        let saveButton = try sut.inspect().find(button: LocalizedConstants.save)
        XCTAssertFalse(saveButton.isDisabled())
    }

    func testHeaderAndActionTitlesUpdateForContinuation() throws {
        let (sut, viewModel, _) = makeSUT()
        let challenge = Challenge(id: UUID(), title: "Read daily", days: 10, state: .completed)
        viewModel.configureForContinuation(from: challenge)

        let headerText = try sut.inspect().find(text: LocalizedConstants.continueChallengeTitle).string()
        XCTAssertEqual(headerText, LocalizedConstants.continueChallengeTitle)

        XCTAssertNoThrow(try sut.inspect().find(button: LocalizedConstants.continueAction))
    }

    func testAddNotesButtonShowsNotesField() throws {
        let (sut, viewModel, _) = makeSUT()
        viewModel.hasNotes = false

        host(sut)
        defer { ViewHosting.expel() }

        let addNotesButton = try sut.inspect().find(button: LocalizedConstants.addNotes)
        try addNotesButton.tap()

        XCTAssertTrue(viewModel.hasNotes)
        XCTAssertNoThrow(try sut.inspect().find(text: LocalizedConstants.notes))
    }

    func testRemoveNotesButtonHidesNotesField() throws {
        let (sut, viewModel, _) = makeSUT()
        viewModel.hasNotes = true

        host(sut)
        defer { ViewHosting.expel() }

        let removeButton = try sut.inspect().find(buttonWithSystemImageName: "xmark.circle.fill")
        try removeButton.tap()

        XCTAssertFalse(viewModel.hasNotes)
        XCTAssertNoThrow(try sut.inspect().find(button: LocalizedConstants.addNotes))
    }

    func testDurationMenuLabelReflectsUnit() throws {
        let (sut, viewModel, _) = makeSUT()

        viewModel.challengeDurationUnit = .days
        XCTAssertNoThrow(try sut.inspect().find(text: LocalizedConstants.days))

        viewModel.challengeDurationUnit = .months
        XCTAssertNoThrow(try sut.inspect().find(text: LocalizedConstants.months))
    }

    func testDurationTextFieldFiltersInput() throws {
        let (sut, viewModel, _) = makeSUT()

        host(sut)
        defer { ViewHosting.expel() }

        let durationField = try sut.inspect().find(textFieldWithPlaceholder: "days")
        try durationField.setInput("00012a3")
        viewModel.updateDurationValueText(viewModel.durationValueText)
        XCTAssertEqual(viewModel.durationValueText, "123")
    }

    func testDaysRangeErrorAppearsWhenFlagTrue() throws {
        let (sut, viewModel, _) = makeSUT()
        viewModel.showDaysRangeError = true

        XCTAssertNoThrow(try sut.inspect().find(text: viewModel.daysRangeErrorMessage))
    }

    func testSaveButtonTapCallsActionsWhenValid() throws {
        let (sut, viewModel, actions) = makeSUT()
        viewModel.title = "  Finish Sprint  "
        viewModel.description = "  Notes  "
        viewModel.reward = "  Coffee  "
        viewModel.hasNotes = true
        viewModel.durationValueText = "7"

        host(sut)
        defer { ViewHosting.expel() }

        let saveButton = try sut.inspect().find(button: LocalizedConstants.save)
        try saveButton.tap()

        guard let challenge = actions.savedChallenge else {
            XCTFail("Expected save to be called")
            return
        }
        XCTAssertEqual(challenge.title, "Finish Sprint")
        XCTAssertEqual(challenge.description, "Notes")
        XCTAssertEqual(challenge.reward, "Coffee")
        XCTAssertEqual(challenge.days, 7)
    }

    func testTitleSubmitTriggersSaveWhenValid() throws {
        let (sut, viewModel, actions) = makeSUT()
        viewModel.title = "Build streak"
        viewModel.durationValueText = "7"

        host(sut)
        defer { ViewHosting.expel() }

        let titleField = try sut.inspect().find(textFieldWithPlaceholder: LocalizedConstants.whatChallengePlaceholder)
        try titleField.callOnSubmit()

        XCTAssertNotNil(actions.savedChallenge)
    }

    private func makeSUT() -> (NewChallengePage, NewChallengeViewModel, ActionsMock) {
        let viewModel = NewChallengeViewModel(
            analyticsService: AnalyticsServiceMock(),
            toastProvider: ToastProviderMock(),
            logger: AppLoggerMock()
        )
        let actions = ActionsMock()
        viewModel.initialize(actions: actions)
        let sut = NewChallengePage(viewModel: viewModel)
        return (sut, viewModel, actions)
    }

    private func host(_ view: NewChallengePage) {
        ViewHosting.host(view: view)
    }
}

@MainActor
private final class ToastProviderMock: ToastProviderProtocol {
    func showToast(message: String, duration: TimeInterval?) {
    }

    func showError(message: String) {
    }

    func showWarning(message: String) {
    }
}

private final actor AnalyticsServiceMock: AnalyticsServiceProtocol {
    func track(event: AnalyticsEvents) {
    }

    func track(event: AnalyticsEvents, properties: [String : String]) {
    }

    func track(error: Error) {
    }

    func track(_ error: Error, message: String) {
    }

    func track(error: Error, properties: [String : String]) {
    }

    func track(error: Error, message: String, properties: [String : String]) {
    }

    func track(errorMessage: String) {
    }

    func track(errorMessage: String, properties: [String : String]) {
    }
}

private struct AppLoggerMock: AppLoggerProtocol {
    func error(_ message: String) { }
    func warning(_ message: String) { }
    func info(_ message: String) { }
    func disable() { }
}

@MainActor
private final class ActionsMock: NewChallengePageActionsProtocol {
    private(set) var savedChallenge: Challenge?

    func onChallengeSaved(_ challenge: Challenge) {
        savedChallenge = challenge
    }

    func onCancelled() {
    }
}

private extension InspectableView where View == ViewType.ClassifiedView {
    func find(text: String) throws -> InspectableView<ViewType.Text> {
        try find(ViewType.Text.self) { view in
            try view.string() == text
        }
    }

    func find(button title: String) throws -> InspectableView<ViewType.Button> {
        try find(ViewType.Button.self) { view in
            try view.labelView().text().string() == title
        }
    }

    func find(buttonWithSystemImageName name: String) throws -> InspectableView<ViewType.Button> {
        try find(ViewType.Button.self) { view in
            try view.labelView().image().actualImage().name() == name
        }
    }

    func find(textFieldWithPlaceholder placeholder: String) throws -> InspectableView<ViewType.TextField> {
        try find(ViewType.TextField.self) { view in
            try view.labelView().text().string() == placeholder
        }
    }
}
