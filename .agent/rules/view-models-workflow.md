---
trigger: always_on
---

1. View Model should contain bussiness logic that controls the UI/View and that updates or retrieves external data only through a Use Case. 

2. ViewModel implementations should be private to the Core package. Only the protocol, defining the interface is exposed publicly. The protocol should conform to the ViewModelProtocol and the implementation should inherit from ViewModel. Use onError func from the base ViewModel to show any errors. For any button clicks or navigations, track the events with AnalyticsServiceProtocol. Add events to AnalyticsEvents when needed. 

3. Do not overuse the analytics. 

4. Do not overuse toasts.

5. Use PageState to track the loading, error and ready state. Do not add any other flags for error/loading states handling. Make use of it in the UI layer, use PageContents when appropriate.

6. Every ViewModel should run on the @MainActor. Use only @Observable for state updates, only use Combine if explicitly told so.

7. Do not declare the default ViewModel initializer in any subclasses if no aditional injections are needed

8. Any kind of navigation in the app, except the TabsNavigation should be done in the coordinators. If a bottom sheet is to be presented, or a new page should be pushed, the presentation should happen in the coordinator using the most appropriate parent viewController. Never use NavigationLinks or bottomSheet modifiers unless explicitly asked to. Only implement navigation using SwiftUI when explicitly asked to.

10. Always default to implementing navigating by the means of coordinators by invoking methods on Action protocols that conform to the coordinator.

11. The navigation in the project from one screen to another is implemented via Actions from ViewModel
    example:
    - The PageA was presented from the CoordinatorA and was passed the ViewModelA
    - A protocol called PageAActions is defined, in the same file as the ViewModelA, containing all the navigation options that PageA requieres
    - CoordinatorA implements PageAActions using UIKit to perfom any requested navigation operation
    - After ViewModelA was instantiated, the coordonator passes itself as the implementer of PageAActions using a method defined on the ViewModelA called - initialize
    - ViewModelA defines navigation function that will be called in the PageA and uses the PageAActions instance to perform the navigation


12. ViewModels can communicate among them by having a common parent Coordinator. 

    Given ViewModelA and ViewModelB are both presented by CoordinatorA. ViewModelB should declare PageBActions that should be implemented by CoordinatorA. CoordinatorA should implement any requirements described in PageBActions, and if any of them include communicating to ViewModelA, CoordinatorA should search for the PageA in its stored view controllers, invoke a function on the page which will in turn route the request to its view model, ViewModelA in this case.

    Example:
    ```
    // CoordinatorA manages navigation for PageA and PageB.
    // Uses a navigation controller to present and switch between pages.
    // ViewModels are resolved from DIContainer and initialized with coordinator actions.

    // CoordinatorA
    - Has a private navigationController for stack management.
    - Holds references to view controllers for PageA and PageB.
    - When initializing, stores the navigationController.

    // Creating PageB:
        - Resolve ViewModelB from DIContainer.
        - Initialize ViewModelB with CoordinatorA as the PageBActions implementer.
        - Create InvitationsPage passing ViewModelB.
        - Wrap in a GenericSUIViewController.

    // Creating PageA:
        - Resolve ViewModelA from DIContainer.
        - Initialize ViewModelA with CoordinatorA as the PageAActions implementer.
        - Create InvitationsPage passing ViewModelA.
        - Wrap in a GenericSUIViewController.

    // Presenting PageB:
        - Create PageB view controller.
        - Store reference.
        - Push onto navigation stack.

    // Presenting PageA:
        - Create PageA view controller.
        - Store reference.
        - Push onto navigation stack.

    // CoordinatorA implements PageAActions:
        - On request to communicate to PageB:
            - Find viewControllerB.
            - Invoke communication method on PageB’s ViewModel through the page view.

    // CoordinatorB implements PageBActions:
        - On request to communicate to PageA:
            - Find viewControllerA.
            - Invoke communication method on PageA’s ViewModel through the page view.
    ```

13. ViewModel files should contain only:
    - the ViewModelProtocol
    - the ActionsProtocol (if needed)
    - extensions for Action conformance (if needed)

    Any other models or enums should be located in separate files grouped in a folder together with the viewmodel file