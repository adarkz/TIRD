//
//  DistractingApp.swift
//  TIRD
//
//  Domain model representing an app that the user wants to block/shield.
//

import Foundation

/// Represents a distracting app that should be blocked/shielded
struct DistractingApp: Identifiable, Codable, Hashable {
    /// Unique identifier for the distracting app
    let id: UUID

    /// User-visible name of the app (e.g., "Instagram", "Twitter")
    var appName: String

    /// Encoded iOS ApplicationToken data from FamilyControls
    /// This is used to identify the app to the Screen Time API
    var applicationTokenData: Data

    /// Whether this app is currently being blocked
    var isBlocked: Bool

    /// When this app was added to the list
    let createdAt: Date

    /// When this app's settings were last updated
    var updatedAt: Date

    /// Initializer with sensible defaults
    init(
        id: UUID = UUID(),
        appName: String,
        applicationTokenData: Data,
        isBlocked: Bool = true,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.appName = appName
        self.applicationTokenData = applicationTokenData
        self.isBlocked = isBlocked
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    /// Toggle the blocked status
    mutating func toggleBlocked() {
        isBlocked.toggle()
        updatedAt = Date()
    }
}

// MARK: - Sample Data for Previews
extension DistractingApp {
    static let sampleApps: [DistractingApp] = [
        DistractingApp(
            appName: "Instagram",
            applicationTokenData: Data(),
            isBlocked: true
        ),
        DistractingApp(
            appName: "Twitter",
            applicationTokenData: Data(),
            isBlocked: true
        ),
        DistractingApp(
            appName: "TikTok",
            applicationTokenData: Data(),
            isBlocked: false
        ),
        DistractingApp(
            appName: "Reddit",
            applicationTokenData: Data(),
            isBlocked: true
        )
    ]
}
