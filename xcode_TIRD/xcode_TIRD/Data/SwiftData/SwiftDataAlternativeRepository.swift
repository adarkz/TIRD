//
//  SwiftDataAlternativeRepository.swift
//  TIRD
//
//  SwiftData implementation of AlternativeRepository.
//

import Foundation
import SwiftData

@MainActor
final class SwiftDataAlternativeRepository: AlternativeRepository {
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func fetchAll() async throws -> [Alternative] {
        let descriptor = FetchDescriptor<AlternativeEntity>(
            sortBy: [SortDescriptor(\.createdAt, order: .forward)]
        )
        let entities = try modelContext.fetch(descriptor)
        return entities.map { $0.toDomainModel() }
    }

    func fetch(id: UUID) async throws -> Alternative? {
        let predicate = #Predicate<AlternativeEntity> { entity in
            entity.id == id
        }
        let descriptor = FetchDescriptor<AlternativeEntity>(predicate: predicate)
        let entities = try modelContext.fetch(descriptor)
        return entities.first?.toDomainModel()
    }

    func create(_ alternative: Alternative) async throws {
        let entity = AlternativeEntity.fromDomainModel(alternative)
        modelContext.insert(entity)
        try modelContext.save()
    }

    func update(_ alternative: Alternative) async throws {
        let predicate = #Predicate<AlternativeEntity> { entity in
            entity.id == alternative.id
        }
        let descriptor = FetchDescriptor<AlternativeEntity>(predicate: predicate)
        let entities = try modelContext.fetch(descriptor)

        guard let entity = entities.first else {
            throw RepositoryError.notFound
        }

        entity.update(from: alternative)
        try modelContext.save()
    }

    func delete(id: UUID) async throws {
        let predicate = #Predicate<AlternativeEntity> { entity in
            entity.id == id
        }
        let descriptor = FetchDescriptor<AlternativeEntity>(predicate: predicate)
        let entities = try modelContext.fetch(descriptor)

        guard let entity = entities.first else {
            throw RepositoryError.notFound
        }

        modelContext.delete(entity)
        try modelContext.save()
    }

    func incrementTimesChosen(id: UUID) async throws {
        let predicate = #Predicate<AlternativeEntity> { entity in
            entity.id == id
        }
        let descriptor = FetchDescriptor<AlternativeEntity>(predicate: predicate)
        let entities = try modelContext.fetch(descriptor)

        guard let entity = entities.first else {
            throw RepositoryError.notFound
        }

        entity.timesChosen += 1
        entity.updatedAt = Date()
        try modelContext.save()
    }
}

// MARK: - Repository Errors
enum RepositoryError: LocalizedError {
    case notFound
    case saveFailed
    case deleteFailed

    var errorDescription: String? {
        switch self {
        case .notFound:
            return "Item not found"
        case .saveFailed:
            return "Failed to save data"
        case .deleteFailed:
            return "Failed to delete data"
        }
    }
}
