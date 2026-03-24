//
//  AppBlockingRepository.swift
//  TIRD
//
//  Repository protocol for managing app blocking functionality.
//

import Foundation

/// Protocol defining operations for app blocking
protocol AppBlockingRepository {
    /// Fetch all distracting apps
    func fetchAll() async throws -> [DistractingApp]

    /// Fetch a specific app by ID
    func fetch(id: UUID) async throws -> DistractingApp?

    /// Add a new app to the blocking list
    func addApp(_ app: DistractingApp) async throws

    /// Update an existing app
    func update(_ app: DistractingApp) async throws

    /// Remove an app from the blocking list
    func removeApp(id: UUID) async throws

    /// Apply shields to all blocked apps (updates ManagedSettings)
    func applyShields() async throws

    /// Remove all shields (updates ManagedSettings)
    func removeAllShields() async throws

    /// Toggle blocking on/off for a specific app
    func toggleBlocking(id: UUID) async throws
}
