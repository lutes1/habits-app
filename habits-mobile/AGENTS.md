# Repository Guidelines
## **Project Structure**
- `Habits.xcworkspace`: Primary Xcode workspace.
- `HabitsApp/`: iOS app, widgets, and Watch app sources (`Habits/`, `HabitsWidgets/`, `HabitsWatch/`, `Sources/`).
- `CommonUI/`, `Core/`, `Data/`, `Domain/`, `Shared/`: Swift Package modules with their own `Package.swift`.
- Tests live alongside packages in `*/Tests/*` (e.g., `Domain/Tests/DomainTests`).
- Docs live in `docs/`.

## **Build, Test, and Development**
- Open the workspace in Xcode for day-to-day work: `open Habits.xcworkspace`.
- Run package tests from the command line:
- Domain package: `swift test --package-path Domain`
- Data package: `swift test --package-path Data`
- CommonUI package: `swift test --package-path CommonUI`
- Shared package: `swift test --package-path Shared`
- App/UI tests are configured in Xcode (see `HabitsApp/Habits.xcodeproj/xcshareddata/xcschemes`).
- After completing a task, run the app on an iPhone 17 simulator using the script in `./scripts/run_iphone17_sim.sh`

## **Co$codeding Style & Naming**
- Swift codebase with module-per-package structure. Match existing naming: `TypeName`, `camelCase`, `PascalCase`.
- Indentation: 4 spaces (follow existing files).
- Keep files focused on a single type or feature (examples throughout `HabitsApp/Habits/Views/` and `Core/Sources/`).
- No repo-wide formatter or linter is configured; keep diffs minimal and consistent with local style.

## **Testing Guidelines**
- XCTest is used for Swift package tests (see `DomainTests`, `DataTests`, `SharedTests`, `CommonUITests`).
- Prefer naming tests after the behavior under test; follow the existing `*Tests.swift` pattern.
- Run only the package you’re working on to keep feedback fast (see commands above).

## **Commit & Pull Request Guidelines**
- Commit history follows a Conventional Commits style like `feat: ...`, `refactor: ...`. Some older commits use capitalized verbs (e.g., `Fixed ...`).
- Keep commit messages short and scoped to a single change.
- PRs should include:
  - A clear summary of user-visible impact.
  - Linked issue or context when available.
  - Screenshots or recordings for UI changes.
  - Notes on tests run (e.g., `swift test --package-path Domain`).

## **Notes**
- CI runs a post-clone step in `ci_scripts/ci_post_clone.sh` to configure Xcode macro validation; avoid removing it without updating CI.
