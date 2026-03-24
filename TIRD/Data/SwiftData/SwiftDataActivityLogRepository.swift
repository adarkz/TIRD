//
//  SwiftDataActivityLogRepository.swift
//  TIRD
//
//  SwiftData implementation of ActivityLogRepository.
//

import Foundation
import SwiftData

@MainActor
final class SwiftDataActivityLogRepository: ActivityLogRepository {
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func log(_ activity: ActivityLog) async throws {
        let entity = ActivityLogEntity.fromDomainModel(activity)
        modelContext.insert(entity)
        try modelContext.save()
    }

    func fetchAll() async throws -> [ActivityLog] {
        let descriptor = FetchDescriptor<ActivityLogEntity>(
            sortBy: [SortDescriptor(\.timestamp, order: .reverse)]
        )
        let entities = try modelContext.fetch(descriptor)
        return entities.compactMap { $0.toDomainModel() }
    }

    func fetch(from startDate: Date, to endDate: Date) async throws -> [ActivityLog] {
        let predicate = #Predicate<ActivityLogEntity> { entity in
            entity.timestamp >= startDate && entity.timestamp <= endDate
        }
        let descriptor = FetchDescriptor<ActivityLogEntity>(
            predicate: predicate,
            sortBy: [SortDescriptor(\.timestamp, order: .reverse)]
        )
        let entities = try modelContext.fetch(descriptor)
        return entities.compactMap { $0.toDomainModel() }
    }

    func fetch(forApp appName: String) async throws -> [ActivityLog] {
        let predicate = #Predicate<ActivityLogEntity> { entity in
            entity.blockedAppName == appName
        }
        let descriptor = FetchDescriptor<ActivityLogEntity>(
            predicate: predicate,
            sortBy: [SortDescriptor(\.timestamp, order: .reverse)]
        )
        let entities = try modelContext.fetch(descriptor)
        return entities.compactMap { $0.toDomainModel() }
    }

    func deleteAll() async throws {
        try modelContext.delete(model: ActivityLogEntity.self)
        try modelContext.save()
    }

    func getCount(for action: ActivityAction) async throws -> Int {
        let predicate = #Predicate<ActivityLogEntity> { entity in
            entity.actionRawValue == action.rawValue
        }
        let descriptor = FetchDescriptor<ActivityLogEntity>(predicate: predicate)
        let entities = try modelContext.fetch(descriptor)
        return entities.count
    }
}
