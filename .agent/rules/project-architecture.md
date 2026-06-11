---
trigger: always_on
---

The project follows the CLEAN like architecture style. Each package is responsible of a layer
- The Shared package contains the most shareable swift logic
- The Data package contains data access logic, it defines implementations and conforms to protocols declared in the Domain package
- The Domain package contains bussiness logic models, usecases and repository declarations
- The Core package contains UX related logic independent of the UI, ViewModels, presentation models
- The HobitonApp app is the UI layer, the SwiftUI pages, UIKit controllers and Coordinators are declared here
    - **ONLY** the Roofing can import SiwftUI/UIKit and use UI components, no other package should use UI components, only abstractions

- When implementing a task or a feature, always keep in mind this structure

- When asked to implement an API endpoint, check wether the route has a related root path in any existing API declaration

- When declaring new API, Repository, UseCase or ViewModel, always register it with the DIContainer in its corresponding package

- When implementing new API protocols other than Atlas or Directory, always use the useDirectoryAuthorizationInterceptor to authorize the endpoints with the interceptor. Never explicitly pass an auth token to an endpoint as a parameter.

- There can be multiple API base urls, they are configured in the DataSetup file, in _initializeNetworkProvider

- The baseurls are declared in EnvironmentUrls and used in the AppEnvironment which in turn is managed
  by EnvironmentService and available in the DIContainer

- When adding new Api endpoints, if the user provides the schema or swagger of the models involved, create any new models that are needed unles specified otherwise.

- Make use of AppLoggerProtocol from the Shared library to always log flows that are not performing as expected, provide explicit messages that correctly describe the problem
