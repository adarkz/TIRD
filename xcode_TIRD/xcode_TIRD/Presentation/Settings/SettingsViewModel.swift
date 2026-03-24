//
//  SettingsViewModel.swift
//  TIRD
//
//  View model for settings screen.
//

import Combine
import Foundation
import FamilyControls
import UIKit

@MainActor
final class SettingsViewModel: ObservableObject {
    @Published var isBlockingEnabled = true
    @Published var alternativesCount = 0
    @Published var blockedAppsCount = 0
    @Published var timesChoseAlternative = 0
    @Published var timesBypassed = 0
    @Published var error: String?
    @Published var showingClearDataAlert = false

    private let alternativeRepository: AlternativeRepository
    private let appBlockingRepository: AppBlockingRepository
    private let activityLogRepository: ActivityLogRepository
    private let familyControlsManager = FamilyControlsManager.shared

    init(
        alternativeRepository: AlternativeRepository,
        appBlockingRepository: AppBlockingRepository,
        activityLogRepository: ActivityLogRepository
    ) {
        self.alternativeRepository = alternativeRepository
        self.appBlockingRepository = appBlockingRepository
        self.activityLogRepository = activityLogRepository

        // Load initial blocking state
        isBlockingEnabled = UserDefaults.appGroup?.bool(forKey: UserDefaultsKeys.isBlockingEnabled) ?? true
    }

    // MARK: - Data Loading

    func loadData() async {
        error = nil

        do {
            // Load counts
            let alternatives = try await alternativeRepository.fetchAll()
            alternativesCount = alternatives.count

            let apps = try await appBlockingRepository.fetchAll()
            blockedAppsCount = apps.filter { $0.isBlocked }.count

            timesChoseAlternative = try await activityLogRepository.getCount(for: .choseAlternative)
            timesBypassed = try await activityLogRepository.getCount(for: .bypassed)
        } catch {
            self.error = "Failed to load statistics"
            AppLogger.logError(error, category: "Settings")
        }
    }

    // MARK: - Blocking Control

    func toggleBlocking(enabled: Bool) async {
        error = nil

        do {
            if enabled {
                // Apply shields to blocked apps
                try await appBlockingRepository.applyShields()
            } else {
                // Remove all shields
                try await appBlockingRepository.removeAllShields()
            }

            // Save preference
            UserDefaults.appGroup?.set(enabled, forKey: UserDefaultsKeys.isBlockingEnabled)

            AppLogger.log("Blocking \(enabled ? "enabled" : "disabled")")
        } catch {
            self.error = "Failed to toggle blocking"
            AppLogger.logError(error, category: "Settings")
            // Revert the toggle
            isBlockingEnabled = !enabled
        }
    }

    // MARK: - Authorization

    var isAuthorized: Bool {
        familyControlsManager.isAuthorized
    }

    var authorizationStatusText: String {
        switch familyControlsManager.authorizationStatus {
        case .notDetermined:
            return "Not Requested"
        case .denied:
            return "Denied"
        case .approved:
            return "Authorized"
        @unknown default:
            return "Unknown"
        }
    }

    func openSystemSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        }
    }

    // MARK: - Data Management

    func clearAllData() async {
        error = nil

        do {
            // Clear all repositories
            let alternatives = try await alternativeRepository.fetchAll()
            for alternative in alternatives {
                try await alternativeRepository.delete(id: alternative.id)
            }

            let apps = try await appBlockingRepository.fetchAll()
            for app in apps {
                try await appBlockingRepository.removeApp(id: app.id)
            }

            try await activityLogRepository.deleteAll()

            // Reload data
            await loadData()

            AppLogger.log("All data cleared")
        } catch {
            self.error = "Failed to clear data"
            AppLogger.logError(error, category: "Settings")
        }
    }

    // MARK: - App Info

    var appVersion: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(version) (\(build))"
    }
}
