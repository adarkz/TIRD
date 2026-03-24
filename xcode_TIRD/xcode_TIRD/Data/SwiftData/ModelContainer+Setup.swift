//
//  ModelContainer+Setup.swift
//  TIRD
//
//  Configuration for SwiftData model container with App Group support.
//

import Foundation
import SwiftData

extension ModelContainer {
    /// App Group identifier for sharing data between app and extensions
    static let appGroupIdentifier = "group.com.tird.app"

    /// Create the shared model container with App Group support
    static func createSharedContainer() throws -> ModelContainer {
        let schema = Schema([
            AlternativeEntity.self,
            DistractingAppEntity.self,
            ActivityLogEntity.self
        ])

        #if DEBUG
        // In debug/simulator, skip App Group (requires capability + developer account).
        // Data won't be shared with extensions, but all UI flows work normally.
        let modelConfiguration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false
        )
        #else
        let modelConfiguration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false,
            groupContainer: .identifier(appGroupIdentifier)
        )
        #endif

        return try ModelContainer(
            for: schema,
            configurations: [modelConfiguration]
        )
    }

    /// Create an in-memory container for testing and previews
    static func createPreviewContainer() throws -> ModelContainer {
        let schema = Schema([
            AlternativeEntity.self,
            DistractingAppEntity.self,
            ActivityLogEntity.self
        ])

        let modelConfiguration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: true
        )

        let container = try ModelContainer(
            for: schema,
            configurations: [modelConfiguration]
        )

        // Add sample data for previews
        let context = container.mainContext
        addSampleData(to: context)

        return container
    }

    /// Add sample data to context for previews
    private static func addSampleData(to context: ModelContext) {
        // Add sample alternatives
        for alternative in Alternative.sampleAlternatives {
            let entity = AlternativeEntity.fromDomainModel(alternative)
            context.insert(entity)
        }

        // Add sample distracting apps
        for app in DistractingApp.sampleApps {
            let entity = DistractingAppEntity.fromDomainModel(app)
            context.insert(entity)
        }

        // Add sample activity logs
        for log in ActivityLog.sampleLogs {
            let entity = ActivityLogEntity.fromDomainModel(log)
            context.insert(entity)
        }

        try? context.save()
    }
}

// MARK: - Shared UserDefaults
extension UserDefaults {
    /// Shared UserDefaults for App Group
    static var appGroup: UserDefaults? {
        UserDefaults(suiteName: ModelContainer.appGroupIdentifier)
    }
}

// MARK: - UserDefaults Keys
enum UserDefaultsKeys {
    static let hasCompletedOnboarding = "hasCompletedOnboarding"
    static let hasRequestedFamilyControlsAuth = "hasRequestedFamilyControlsAuth"
    static let isBlockingEnabled = "isBlockingEnabled"
}
