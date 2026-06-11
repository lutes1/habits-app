import XCTest
@testable import Core
import Domain
import Shared

final class NewChallengeViewModelTests: XCTestCase, @unchecked Sendable {
    @MainActor
    func testIsValidRequiresNonEmptyTitleAndPositiveDays() {
        let viewModel = makeViewModel()

        viewModel.title = "   "
        viewModel.challengeDefinition.days = 1
        XCTAssertFalse(viewModel.isValid)

        viewModel.title = "Challenge"
        viewModel.challengeDefinition.days = 0
        XCTAssertFalse(viewModel.isValid)

        viewModel.title = "  Challenge  "
        viewModel.challengeDefinition.days = 3
        XCTAssertTrue(viewModel.isValid)
    }

    @MainActor
    func testCancelInvokesActions() {
        let viewModel = makeViewModel()
        let actions = ActionsMock()
        viewModel.initialize(actions: actions)

        viewModel.cancel()

        XCTAssertEqual(actions.cancelledCallCount, 1)
    }

    @MainActor
    func testSaveDoesNothingWhenInvalid() {
        let viewModel = makeViewModel()
        let actions = ActionsMock()
        viewModel.initialize(actions: actions)

        viewModel.title = "   "
        viewModel.challengeDefinition.days = 0

        viewModel.save()

        XCTAssertNil(actions.savedChallenge)
    }

    @MainActor
    func testSaveBuildsChallengeWithTrimmedFieldsAndNotes() {
        let viewModel = makeViewModel()
        let actions = ActionsMock()
        viewModel.initialize(actions: actions)

        viewModel.title = "  My Challenge  "
        viewModel.description = "  Notes  "
        viewModel.reward = "  Gift  "
        viewModel.hasNotes = true
        viewModel.challengeDefinition.days = 7

        let before = Date()
        viewModel.save()
        let after = Date()

        guard let challenge = actions.savedChallenge else {
            XCTFail("Expected challenge to be saved")
            return
        }

        XCTAssertEqual(challenge.title, "My Challenge")
        XCTAssertEqual(challenge.description, "Notes")
        XCTAssertEqual(challenge.reward, "Gift")
        XCTAssertEqual(challenge.days, 7)
        XCTAssertEqual(challenge.order, 0)
        XCTAssertGreaterThanOrEqual(challenge.createdAt, before)
        XCTAssertLessThanOrEqual(challenge.createdAt, after)
    }

    @MainActor
    func testSaveOmitsDescriptionAndRewardWhenNotProvided() {
        let viewModel = makeViewModel()
        let actions = ActionsMock()
        viewModel.initialize(actions: actions)

        viewModel.title = "Challenge"
        viewModel.description = "  Should be ignored  "
        viewModel.reward = "   "
        viewModel.hasNotes = false
        viewModel.challengeDefinition.days = 4

        viewModel.save()

        guard let challenge = actions.savedChallenge else {
            XCTFail("Expected challenge to be saved")
            return
        }

        XCTAssertNil(challenge.description)
        XCTAssertNil(challenge.reward)
    }

    @MainActor
    private func makeViewModel() -> NewChallengeViewModel {
        NewChallengeViewModel(
            analyticsService: AnalyticsServiceMock(),
            toastProvider: ToastProviderMock(),
            logger: AppLoggerMock()
        )
    }
}

@MainActor
private final class ActionsMock: NewChallengePageActionsProtocol {
    var savedChallenge: Challenge?
    var cancelledCallCount: Int = 0

    func onChallengeSaved(_ challenge: Challenge) {
        savedChallenge = challenge
    }

    func onCancelled() {
        cancelledCallCount += 1
    }
}

private struct AppLoggerMock: AppLoggerProtocol {
    func error(_ message: String) { }
    func warning(_ message: String) { }
    func info(_ message: String) { }
    func disable() { }
}
