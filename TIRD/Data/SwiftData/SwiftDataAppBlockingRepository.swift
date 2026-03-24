//
//  SwiftDataAppBlockingRepository.swift
//  TIRD
//
//  SwiftData implementation of AppBlockingRepository.
//

import Foundation
import SwiftData

@MainActor
final class SwiftDataAppBlockingRepository: AppBlockingRepository {
    private let modelContext: ModelContext
    private let managedSettingsManager: ManagedSettingsManager

    init(
        modelContext: ModelContext,
        managedSettingsManager: ManagedSettingsManager
    ) {
        self.modelContext = modelContext
        self.managedSettingsManager = managedSettingsManager
    }

    func fetchAll() async throws -> [DistractingApp] {
        let descriptor = FetchDescriptor<DistractingAppEntity>(
            sortBy: [SortDescriptor(\.appName, order: .forward)]
        )
        let entities = try modelContext.fetch(descriptor)
        return entities.map { $0.toDomainModel() }
    }

    func fetch(id: UUID) async throws -> DistractingApp? {
        let predicate = #Predicate<DistractingAppEntity> { entity in
            entity.id == id
        }
        let descriptor = FetchDescriptor<DistractingAppEntity>(predicate: predicate)
        let entities = try modelContext.fetch(descriptor)
        return entities.first?.toDomainModel()
    }

    func addApp(_ app: DistractingApp) async throws {
        let entity = DistractingAppEntity.fromDomainModel(app)
        modelContext.insert(entity)
        try modelContext.save()

        // Apply shields immediately
        try await applyShields()
    }

    func update(_ app: DistractingApp) async throws {
        let predicate = #Predicate<DistractingAppEntity> { entity in
            entity.id == app.id
        }
        let descriptor = FetchDescriptor<DistractingAppEntity>(predicate: predicate)
        let entities = try modelContext.fetch(descriptor)

        guard let entity = entities.first else {
            throw RepositoryError.notFound
        }

        entity.update(from: app)
        try modelContext.save()

        // Reapply shields after update
        try await applyShields()
    }

    func removeApp(id: UUID) async throws {
        let predicate = #Predicate<DistractingAppEntity> { entity in
            entity.id == id
        }
        let descriptor = FetchDescriptor<DistractingAppEntity>(predicate: predicate)
        let entities = try modelContext.fetch(descriptor)

        guard let entity = entities.first else {
            throw RepositoryError.notFound
        }

        modelContext.delete(entity)
        try modelContext.save()

        // Reapply shields after removal
        try await applyShields()
    }

    func applyShields() async throws {
        // Fetch all blocked apps
        let predicate = #Predicate<DistractingAppEntity> { entity in
            entity.isBlocked == true
        }
        let descriptor = FetchDescriptor<DistractingAppEntity>(predicate: predicate)
        let entities = try modelContext.fetch(descriptor)

        let blockedApps = entities.map { $0.toDomainModel() }

        // Apply shields via ManagedSettingsManager
        try await managedSettingsManager.shieldApplications(blockedApps)
    }

    func removeAllShields() async throws {
        try await managedSettingsManager.clearAllShields()
    }

    func toggleBlocking(id: UUID) async throws {
        let predicate = #Predicate<DistractingAppEntity> { entity in
            entity.id == id
        }
        let descriptor = FetchDescriptor<DistractingAppEntity>(predicate: predicate)
        let entities = try modelContext.fetch(descriptor)

        guard let entity = entities.first else {
            throw RepositoryError.notFound
        }

        entity.isBlocked.toggle()
        entity.updatedAt = Date()
        try modelContext.save()

        // Reapply shields after toggle
        try await applyShields()
    }
}
