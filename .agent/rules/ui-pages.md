---
trigger: always_on
---

1. Every page should have a corresponding ViewModel associated with it when constructed

2. The only way to communicate to the outside of the UI package from within a page should be by the way of its ViewModel

3. Refrain from adding a #Preview for a page unless explicitly asked to do so

4. The UI inside the page should contain strictly UI related logic. Any logic not directly involving UI elements or UI values like opacity, blur etc., should be extracted to the ViewModel.

    Example: The validation logic on these two modifiers should reside in the ViewModel and exposed via a property or method
    BAD:
    ```
    TextField(...)
        .disabled(viewModel.isLoading || viewModel.username.isEmpty || viewModel.password.isEmpty)
    ```

    GOOD:
    ```
    TextField(...)
        .disabled(viewModel.isValid)
    ```

    Refrain from extracting UI specific values like opacity, blur radius or colors to the view model. Only extract bussiness logic related values and keep the UI values in the page.

    BAD:
    ```
    TextField(...)
        .opacity(viewModel.opacityValye)
    ```

    GOOD:
    ```
    TextField(...)
        .disabled(viewModel.isValid ? 0.5 : 1)
    ```

5. Pages should never access ViewModels directly, the dependency should always be on the corresponding protocol. 

6. If the user explicitly requests a preview for a page, add a mocked implementation for the ViewModel, conforming to the 
corresponding protocol, below the #Preview expression

7. When implementing the UI of a page, always consider the App/Views/System Design folder. 
The System Design elements should be prefixed with RP. When asked to implement a new UI element like a Button that 
should be customized in some way, and there is no RPButton available - create it, and make it reusable and configurable.

8. Never use colors outside of the AssetCatalog colors from the Resources folder of the Roofing package. Only use colors from Color+DesignSystem.swift extension.

9. The page file should contain only:
    - the page View
    - any private subviews that should be extracted and are not reusable outside of this page

    Any other models, reusable view that can be part of other pages in the app, should be located in other appropriate folders.

10. Any raw strings used as placeholders, or text labes, should be extracted to the view model file as a separate enum with static fields for each raw string
    example: 
    for a text in PageA
    ```
        Text("This is a cool text")
    ```
    the text should be extracted in the ViewModelA file, under the ViewModel definition as
    ```
        enum APageConstants {
            public static let coolTextFieldName = "This is a cool text"
        }
    ```
    and the page should look as
    ```
        Text(APageConstants.coolTextFieldName)
    ```

11. Always prefer overlay modifiers over ZStack