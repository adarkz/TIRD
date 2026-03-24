//
//  FamilyControlsManager.swift
//  TIRD
//
//  Manager for requesting and checking Family Controls authorization.
//

import Combine
import Foundation
import FamilyControls

/// Manager for Family Controls authorization
@MainActor
final class FamilyControlsManager: ObservableObject {
    /// Singleton instance
    static let shared = FamilyControlsManager()

    /// Current authorization status
    @Published private(set) var authorizationStatus: AuthorizationStatus = .notDetermined

    private let authorizationCenter = AuthorizationCenter.shared

    private init() {
        updateAuthorizationStatus()
    }

    /// Request Family Controls authorization from the user
    func requestAuthorization() async throws {
        AppLogger.log("Requesting Family Controls authorization")

        do {
            try await authorizationCenter.requestAuthorization(for: .individual)
            updateAuthorizationStatus()
            AppLogger.log("Family Controls authorization granted")

            // Save that we've requested authorization
            UserDefaults.appGroup?.set(true, forKey: UserDefaultsKeys.hasRequestedFamilyControlsAuth)
        } catch {
            AppLogger.logError(error, category: "FamilyControls")
            updateAuthorizationStatus()
            throw FamilyControlsError.authorizationDenied
        }
    }

    /// Check if authorization has been granted
    var isAuthorized: Bool {
        authorizationStatus == .approved
    }

    /// Update the authorization status
    private func updateAuthorizationStatus() {
        authorizationStatus = authorizationCenter.authorizationStatus
    }

    /// Check authorization status without requesting
    func checkAuthorizationStatus() {
        updateAuthorizationStatus()
    }
}

// MARK: - Errors
enum FamilyControlsError: LocalizedError {
    case authorizationDenied
    case authorizationNotDetermined

    var errorDescription: String? {
        switch self {
        case .authorizationDenied:
            return "Family Controls authorization was denied. Please enable it in Settings."
        case .authorizationNotDetermined:
            return "Family Controls authorization has not been requested yet."
        }
    }
}
