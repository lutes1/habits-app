//
//  DataRegisterer.swift
//  Data
//
//  Created by Petru Lutenco on 31.10.2023.
//

import Papyrus
import Foundation
import Shared
import Domain
import PublicInitialiserMacro
import KeychainAccess
import SwiftData

@PublicInitialiser
public class DataSetup: RegistererProtocol {
    private let _appGroupIdentifier = "group.petrulutenco.habitsapp"
    private let _keychainService = "com.petrulutenco.habitsapp.shared"
    private let _keychainAccessGroup = "5N7G6652UB.com.petrulutenco.habitsapp.sharedkeychain"

    public func setup(with container: DIContainer) async {
        await _setupInternal(
            container: container,
            includeUserIdCheck: true,
            includeNetworking: true,
            includeWatchSync: true,
            includeFirstLaunchCheck: true,
            includeLegacyStoreMigration: true
        )
    }
    
    public func setupForWidgets(with container: DIContainer) async {
        await _setupInternal(
            container: container,
            includeUserIdCheck: false,
            includeNetworking: true,
            includeWatchSync: false,
            includeFirstLaunchCheck: false,
            includeLegacyStoreMigration: false
        )
    }
    
    public func setupForWatch(with container: DIContainer) async {
        await _setupInternal(
            container: container,
            includeUserIdCheck: false,  // Watch should not create userId
            includeNetworking: true,
            includeWatchSync: true,
            includeFirstLaunchCheck: false,
            includeLegacyStoreMigration: false
        )
    }
    
    // MARK: - Private Setup
    
    /// Core setup function used by all public setup methods
    /// - Parameters:
    ///   - container: DI container for registration
    ///   - includeUserIdCheck: Whether to ensure userId exists in keychain
    ///   - includeNetworking: Whether to register network-related dependencies
    ///   - includeWatchSync: Whether to register watch sync repositories
    ///   - includeFirstLaunchCheck: Whether to check and handle first launch
    ///   - includeLegacyStoreMigration: Whether to run one-time migration from the legacy app group store
    private func _setupInternal(
        container: DIContainer,
        includeUserIdCheck: Bool,
        includeNetworking: Bool,
        includeWatchSync: Bool,
        includeFirstLaunchCheck: Bool,
        includeLegacyStoreMigration: Bool
    ) async {
        // Always register storages and repositories
        _registerStorages(in: container)

        if includeLegacyStoreMigration {
            _migrateLegacyStoreIfNeeded(container)
        }
        
        if includeUserIdCheck {
            await _ensureUserIdExists(container)
        }
        
        if includeNetworking {
            _registerEnvironmentService(in: container)
            _registerApis(in: container)
            _registerNetworkErrorServices(in: container)
        }
        
        _registerRepositories(in: container)
        
        if includeWatchSync {
            _registerWatchSyncRepositories(in: container)
        }
        
        if includeFirstLaunchCheck {
            await _checkFirstLaunch(container)
        }
    }
    
    private func _registerApis(in container: DIContainer) {
        container.register(AuthorizationInterceptor.self, with: AuthorizationInterceptor.init)
        container.register(Provider.self, factory: _initializeNetworkProvider)
        container.register(AppUpdateApiProtocol.self, with: AppUpdateApiProtocolAPI.init, scope: .singleton)
        container.register(HabitsApiProtocol.self, with: HabitsApiProtocolAPI.init, scope: .singleton)
    }
    
    private func _initializeNetworkProvider(resolver: DIResolver) -> Provider {
        let environmentService = resolver.resolve(EnvironmentServiceProtocol.self)
        let authorizationInterceptor = resolver.resolve(AuthorizationInterceptor.self)
        
        let baseUrl = environmentService.getSelectedEnvironment().baseUrl
        let urlSession = URLSession.shared
        urlSession.configuration.waitsForConnectivity = true
        urlSession.configuration.timeoutIntervalForRequest = 60
        urlSession.configuration.timeoutIntervalForResource = 60 * 60
        
        return Provider(baseURL: baseUrl, urlSession: urlSession, interceptors: [authorizationInterceptor])
    }
    
    private func _registerNetworkErrorServices(in container: DIContainer) {
        container.register(NetworkErrorDecodingServiceProtocol.self, with: NetworkErrorDecodingService.init, scope: .singleton)
    }
    
    private func _registerEnvironmentService(in container: DIContainer) {
        container.register(EnvironmentServiceProtocol.self, with: EnvironmentService.init)
    }
    
    private func _registerStorages(in container: DIContainer) {
        let userDefaultsService: UserDefaults = UserDefaults(suiteName: _appGroupIdentifier)!
        container.register(UserDefaults.self, as: userDefaultsService, scope: .singleton)
        
        _registerLocalDatabase(in: container)
        
        container.register(LocalStorageRepositoryProtocol.self, with: LocalStorageRepository.init, scope: .singleton)
        
        let keychain = Keychain(service: _keychainService, accessGroup: _keychainAccessGroup).synchronizable(true)
        container.register(Keychain.self, as: keychain, scope: .singleton)
        
        container.register(KeychainServiceProtocol.self, with: KeychainService.init, scope: .singleton)
        container.register(SecureStorageRepositoryProtocol.self, with: SecureStorageRepository.init, scope: .singleton)
    }

    private func _registerRepositories(in container: DIContainer) {
        container.register(AppUpdateRepositoryProtocol.self, with: AppUpdateRepository.init, scope: .singleton)
        container.register(HabitsRepositoryProtocol.self, with: HabitsRepository.init, scope: .singleton)
        container.register(ChallengesRepositoryProtocol.self, with: ChallengesRepository.init, scope: .singleton)

        // Register local data repository for sync operations
        container.register(LocalHabitsDataRepositoryProtocol.self, with: LocalHabitsDataRepository.init, scope: .singleton)
        container.register(LocalChallengesDataRepositoryProtocol.self, with: LocalChallengesDataRepository.init, scope: .singleton)

        // Register sync repository
        container.register(SyncRepositoryProtocol.self, with: SyncRepository.init, scope: .singleton)
        
        // Register WatchConnectivityService for both platforms
        #if os(iOS) || os(watchOS)
        container.register(WatchConnectivityServiceProtocol.self, with: WatchConnectivityService.init, scope: .singleton)
        #endif
    }

    /// Register watch sync repositories based on platform
    /// - iOS: Registers PhoneSyncRepository for phone-to-watch sync
    /// - watchOS: Registers WatchSyncRepository for watch-to-phone sync
    private func _registerWatchSyncRepositories(in container: DIContainer) {
        #if os(iOS)
        // Register PhoneSyncRepository for iOS (phone-side watch sync)
        container.register(PhoneSyncRepositoryProtocol.self, with: PhoneSyncRepository.init, scope: .singleton)
        #elseif os(watchOS)
        // Register WatchSyncRepository for watchOS (watch-side phone sync)
        container.register(WatchSyncRepositoryProtocol.self, with: WatchSyncRepository.init, scope: .singleton)
        #endif
    }

    private func _registerLocalDatabase(in container: DIContainer) {
        do {
            let schema = _schema
            let databaseUsageType = resolveDatabaseUsageType()
            let modelConfiguration: ModelConfiguration

            if databaseUsageType == .inMemory {
                modelConfiguration = ModelConfiguration(isStoredInMemoryOnly: true)
            } else {
                let databaseName = databaseUsageType.databseName
                modelConfiguration = ModelConfiguration(
                    databaseName,
                    groupContainer: .identifier(_appGroupIdentifier)
                )
            }

            let modelContainer = try ModelContainer(for: schema, configurations: modelConfiguration)
            
            container.register(ModelContainer.self, as: modelContainer, scope: .singleton)
        } catch {
            print("Unable to create ModelContainer: \(error)")
        }
    }

    private var _schema: Schema {
        Schema([
            HabitPersistenceModel.self,
            HabitCompletionPersistenceModel.self,
            ChallengePersistenceModel.self,
            ChallengeCompletionPersistenceModel.self,
            ChallengeStartRecordPersistenceModel.self
        ])
    }

    private func _migrateLegacyStoreIfNeeded(_ container: DIContainer) {
        LegacyStoreMigrationHelper(
            logger: container.resolve(AppLoggerProtocol.self),
            userDefaults: container.resolve(UserDefaults.self),
            targetContainer: container.resolve(ModelContainer.self),
            schema: _schema,
            currentDatabaseUsageType: resolveDatabaseUsageType(),
        )
        .migrate()
    }

    private func _ensureUserIdExists(_ container: DIContainer) async {
        let logger = DIContainer.shared.resolve(AppLoggerProtocol.self)
        let secureStorage = container.resolve(SecureStorageRepositoryProtocol.self)
        
        let existingUserId = await secureStorage.getUserId()
        
        if existingUserId == nil {
            // Generate new userId
            let newUserId = UUID().uuidString
            await secureStorage.setUserId(newUserId)
            logger.info("Generated and stored new userId in shared keychain: \(newUserId)")
        } else {
            logger.info("UserId already exists in keychain: \(existingUserId!)")
        }
    }

    private func _checkFirstLaunch(_ container: DIContainer) async {
        let logger = DIContainer.shared.resolve(AppLoggerProtocol.self)
        let localStorageRepo = container.resolve(LocalStorageRepositoryProtocol.self)
        
        if !localStorageRepo.wasPreviouslyLaunched() {
            logger.info("App launched for the first time")
            let keychainService = container.resolve(SecureStorageRepositoryProtocol.self)
            await keychainService.clean()
            
            localStorageRepo.setWasPreviouslyLaunched(true)
            logger.info("wasPreviouslyLaunched set to true ")
        }
    }
}
