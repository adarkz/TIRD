//
//  ManagedSettingsManager.swift
//  TIRD
//
//  Manager for applying shields to apps using ManagedSettings framework.
//

import Combine
import Foundation
import FamilyControls
import ManagedSettings

/// Protocol for ManagedSettings operations (allows for mocking)
protocol ManagedSettingsManager {
    func shieldApplications(_ apps: [DistractingApp]) async throws
    func clearAllShields() async throws
}

// MARK: - Real Implementation
/// Real implementation using ManagedSettings API
@MainActor
final class RealManagedSettingsManager: ManagedSettingsManager {
    private let store = ManagedSettingsStore()

    func shieldApplications(_ apps: [DistractingApp]) async throws {
        AppLogger.log("Applying shields to \(apps.count) apps")

        // Convert DistractingApp models to ApplicationTokens
        var tokens = Set<ApplicationToken>()

        for app in apps {
            guard app.isBlocked else { continue }

            // Decode the ApplicationToken from stored data
            do {
                let token = try JSONDecoder().decode(ApplicationToken.self, from: app.applicationTokenData)
                tokens.insert(token)
            } catch {
                AppLogger.logError(error, category: "ManagedSettings")
                // Continue with other apps even if one fails to decode
                continue
            }
        }

        // Apply shields to the applications
        store.shield.applications = tokens.isEmpty ? nil : tokens

        AppLogger.log("Successfully applied shields to \(tokens.count) apps")
    }

    func clearAllShields() async throws {
        AppLogger.log("Clearing all shields")
        store.shield.applications = nil
        AppLogger.log("All shields cleared")
    }
}

// MARK: - Mock Implementation
/// Mock implementation for development and testing
@MainActor
final class MockManagedSettingsManager: ManagedSettingsManager {
    // Track shielded apps for testing
    private(set) var shieldedApps: [DistractingApp] = []

    func shieldApplications(_ apps: [DistractingApp]) async throws {
        AppLogger.log("MOCK: Applying shields to \(apps.count) apps")
        shieldedApps = apps.filter { $0.isBlocked }
        AppLogger.log("MOCK: Successfully applied shields to \(shieldedApps.count) apps")
    }

    func clearAllShields() async throws {
        AppLogger.log("MOCK: Clearing all shields")
        shieldedApps.removeAll()
        AppLogger.log("MOCK: All shields cleared")
    }

    // Helper for testing
    func getShieldedAppCount() -> Int {
        shieldedApps.count
    }
}

// MARK: - Factory
/// Factory for creating the appropriate ManagedSettingsManager based on feature flags
final class ManagedSettingsManagerFactory {
    static func create() -> ManagedSettingsManager {
        if FeatureFlags.screenTimeEnabled {
            AppLogger.log("Using RealManagedSettingsManager")
            return RealManagedSettingsManager()
        } else {
            AppLogger.log("Using MockManagedSettingsManager")
            return MockManagedSettingsManager()
        }
    }
}
