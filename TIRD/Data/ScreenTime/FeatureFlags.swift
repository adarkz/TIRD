//
//  FeatureFlags.swift
//  TIRD
//
//  Feature flags for toggling between real and mock implementations.
//

import Foundation

/// Feature flags for controlling app behavior
struct FeatureFlags {
    /// Toggle between real Screen Time API and mock implementation
    /// Set to true once Apple Family Controls entitlement is approved
    static var screenTimeEnabled: Bool {
        // Check if we're running in DEBUG mode
        #if DEBUG
        // Allow override via environment variable for testing
        if let override = ProcessInfo.processInfo.environment["SCREEN_TIME_ENABLED"] {
            return override == "1" || override.lowercased() == "true"
        }
        return false  // Default to mock in debug
        #else
        return true   // Use real implementation in release
        #endif
    }

    /// Whether to use verbose logging
    static var verboseLogging: Bool {
        #if DEBUG
        return true
        #else
        return false
        #endif
    }
}

/// Logger helper for feature-gated logging
struct AppLogger {
    static func log(_ message: String, category: String = "TIRD") {
        if FeatureFlags.verboseLogging {
            print("[\(category)] \(message)")
        }
    }

    static func logError(_ error: Error, category: String = "TIRD") {
        if FeatureFlags.verboseLogging {
            print("[\(category)] ERROR: \(error.localizedDescription)")
        }
    }
}
