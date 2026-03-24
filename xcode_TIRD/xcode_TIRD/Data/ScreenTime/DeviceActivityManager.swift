//
//  DeviceActivityManager.swift
//  TIRD
//
//  Manager for setting up device activity monitoring (optional for MVP).
//

import Combine
import Foundation
import DeviceActivity
import FamilyControls

/// Manager for monitoring device activity
@MainActor
final class DeviceActivityManager: ObservableObject {
    private let center = DeviceActivityCenter()
    private let activityName = DeviceActivityName("tird.monitoring")

    /// Start monitoring blocked apps
    func startMonitoring() async throws {
        guard FeatureFlags.screenTimeEnabled else {
            AppLogger.log("MOCK: Would start device activity monitoring")
            return
        }

        AppLogger.log("Starting device activity monitoring")

        // For MVP, we don't need complex scheduling
        // The shield will appear automatically when apps are launched
        // This is here as a placeholder for future enhancements

        AppLogger.log("Device activity monitoring started")
    }

    /// Stop monitoring
    func stopMonitoring() {
        guard FeatureFlags.screenTimeEnabled else {
            AppLogger.log("MOCK: Would stop device activity monitoring")
            return
        }

        AppLogger.log("Stopping device activity monitoring")
        center.stopMonitoring([activityName])
        AppLogger.log("Device activity monitoring stopped")
    }
}
