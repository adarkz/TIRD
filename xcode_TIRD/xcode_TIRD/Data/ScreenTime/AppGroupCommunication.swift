//
//  AppGroupCommunication.swift
//  TIRD
//
//  Utilities for communication between main app and extensions via App Groups.
//

import Combine
import Foundation

/// Keys for shared UserDefaults
enum AppGroupKeys {
    /// List of alternative IDs (encoded as JSON)
    static let alternativesListKey = "shared.alternatives.list"

    /// Last selected alternative ID
    static let lastSelectedAlternativeKey = "shared.alternative.lastSelected"

    /// Timestamp of last shield interaction
    static let lastShieldInteractionKey = "shared.shield.lastInteraction"

    /// Name of app that was last blocked
    static let lastBlockedAppNameKey = "shared.app.lastBlocked"
}

/// Helper for managing App Group communication
final class AppGroupCommunication {
    private let defaults: UserDefaults?

    init() {
        self.defaults = UserDefaults.appGroup
    }

    // MARK: - Alternatives List

    /// Save simplified alternative data for extensions to access
    func saveAlternativesList(_ alternatives: [Alternative]) {
        let simplified = alternatives.map { alternative in
            [
                "id": alternative.id.uuidString,
                "title": alternative.title,
                "description": alternative.description,
                "icon": alternative.icon
            ]
        }

        if let data = try? JSONSerialization.data(withJSONObject: simplified) {
            defaults?.set(data, forKey: AppGroupKeys.alternativesListKey)
        }
    }

    /// Retrieve alternatives list (for extensions)
    func getAlternativesList() -> [[String: String]]? {
        guard let data = defaults?.data(forKey: AppGroupKeys.alternativesListKey),
              let list = try? JSONSerialization.jsonObject(with: data) as? [[String: String]] else {
            return nil
        }
        return list
    }

    // MARK: - Last Selected Alternative

    /// Save the ID of the alternative that was just selected
    func saveLastSelectedAlternative(id: UUID) {
        defaults?.set(id.uuidString, forKey: AppGroupKeys.lastSelectedAlternativeKey)
        defaults?.set(Date().timeIntervalSince1970, forKey: AppGroupKeys.lastShieldInteractionKey)
    }

    /// Get the last selected alternative ID (for main app to process)
    func getLastSelectedAlternativeID() -> UUID? {
        guard let idString = defaults?.string(forKey: AppGroupKeys.lastSelectedAlternativeKey) else {
            return nil
        }
        return UUID(uuidString: idString)
    }

    /// Clear the last selected alternative (after processing)
    func clearLastSelectedAlternative() {
        defaults?.removeObject(forKey: AppGroupKeys.lastSelectedAlternativeKey)
    }

    // MARK: - Last Blocked App

    /// Save the name of the app that was last blocked
    func saveLastBlockedApp(name: String) {
        defaults?.set(name, forKey: AppGroupKeys.lastBlockedAppNameKey)
    }

    /// Get the last blocked app name
    func getLastBlockedAppName() -> String? {
        defaults?.string(forKey: AppGroupKeys.lastBlockedAppNameKey)
    }
}
