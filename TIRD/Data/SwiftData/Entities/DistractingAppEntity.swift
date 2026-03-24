//
//  DistractingAppEntity.swift
//  TIRD
//
//  SwiftData entity for persisting DistractingApp models.
//

import Foundation
import SwiftData

@Model
final class DistractingAppEntity {
    @Attribute(.unique) var id: UUID
    var appName: String
    var applicationTokenData: Data
    var isBlocked: Bool
    var createdAt: Date
    var updatedAt: Date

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
}

// MARK: - Domain Model Conversion
extension DistractingAppEntity {
    /// Convert entity to domain model
    func toDomainModel() -> DistractingApp {
        DistractingApp(
            id: id,
            appName: appName,
            applicationTokenData: applicationTokenData,
            isBlocked: isBlocked,
            createdAt: createdAt,
            updatedAt: updatedAt
        )
    }

    /// Create entity from domain model
    static func fromDomainModel(_ model: DistractingApp) -> DistractingAppEntity {
        DistractingAppEntity(
            id: model.id,
            appName: model.appName,
            applicationTokenData: model.applicationTokenData,
            isBlocked: model.isBlocked,
            createdAt: model.createdAt,
            updatedAt: model.updatedAt
        )
    }

    /// Update entity from domain model
    func update(from model: DistractingApp) {
        self.appName = model.appName
        self.applicationTokenData = model.applicationTokenData
        self.isBlocked = model.isBlocked
        self.updatedAt = Date()
    }
}
