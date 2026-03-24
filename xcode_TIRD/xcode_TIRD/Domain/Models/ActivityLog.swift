//
//  ActivityLog.swift
//  TIRD
//
//  Domain model for tracking user interactions with blocked apps.
//

import Foundation

/// Types of actions that can be logged
enum ActivityAction: String, Codable {
    case choseAlternative    // User selected an alternative activity
    case bypassed           // User chose "Continue Anyway"
    case shieldShown        // Shield was displayed to user
}

/// Log entry tracking user interaction with a blocked app
struct ActivityLog: Identifiable, Codable {
    /// Unique identifier for the log entry
    let id: UUID

    /// The action that was taken
    let action: ActivityAction

    /// Name of the app that was blocked
    let blockedAppName: String

    /// ID of the alternative that was chosen (if action was choseAlternative)
    let alternativeId: UUID?

    /// Title of the alternative that was chosen (denormalized for easier querying)
    let alternativeTitle: String?

    /// When this action occurred
    let timestamp: Date

    /// Optional additional context
    let context: String?

    /// Initializer
    init(
        id: UUID = UUID(),
        action: ActivityAction,
        blockedAppName: String,
        alternativeId: UUID? = nil,
        alternativeTitle: String? = nil,
        timestamp: Date = Date(),
        context: String? = nil
    ) {
        self.id = id
        self.action = action
        self.blockedAppName = blockedAppName
        self.alternativeId = alternativeId
        self.alternativeTitle = alternativeTitle
        self.timestamp = timestamp
        self.context = context
    }
}

// MARK: - Convenience Initializers
extension ActivityLog {
    /// Create a log entry for when user chose an alternative
    static func choseAlternative(
        _ alternative: Alternative,
        forApp appName: String
    ) -> ActivityLog {
        ActivityLog(
            action: .choseAlternative,
            blockedAppName: appName,
            alternativeId: alternative.id,
            alternativeTitle: alternative.title
        )
    }

    /// Create a log entry for when user bypassed the shield
    static func bypassed(appName: String) -> ActivityLog {
        ActivityLog(
            action: .bypassed,
            blockedAppName: appName
        )
    }

    /// Create a log entry for when shield was shown
    static func shieldShown(appName: String) -> ActivityLog {
        ActivityLog(
            action: .shieldShown,
            blockedAppName: appName
        )
    }
}

// MARK: - Sample Data for Previews
extension ActivityLog {
    static let sampleLogs: [ActivityLog] = [
        ActivityLog(
            action: .choseAlternative,
            blockedAppName: "Instagram",
            alternativeId: UUID(),
            alternativeTitle: "Go for a walk",
            timestamp: Date().addingTimeInterval(-3600)
        ),
        ActivityLog(
            action: .bypassed,
            blockedAppName: "Twitter",
            timestamp: Date().addingTimeInterval(-7200)
        ),
        ActivityLog(
            action: .choseAlternative,
            blockedAppName: "TikTok",
            alternativeId: UUID(),
            alternativeTitle: "Read a book",
            timestamp: Date().addingTimeInterval(-10800)
        )
    ]
}
