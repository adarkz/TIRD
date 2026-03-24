//
//  AlternativeEntity.swift
//  TIRD
//
//  SwiftData entity for persisting Alternative models.
//

import Foundation
import SwiftData

@Model
final class AlternativeEntity {
    @Attribute(.unique) var id: UUID
    var title: String
    var desc: String  // 'description' is a reserved property name in SwiftData
    var icon: String
    var timesChosen: Int
    var createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        title: String,
        description: String = "",
        icon: String = "star.fill",
        timesChosen: Int = 0,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.desc = description
        self.icon = icon
        self.timesChosen = timesChosen
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

// MARK: - Domain Model Conversion
extension AlternativeEntity {
    /// Convert entity to domain model
    func toDomainModel() -> Alternative {
        Alternative(
            id: id,
            title: title,
            description: desc,
            icon: icon,
            timesChosen: timesChosen,
            createdAt: createdAt,
            updatedAt: updatedAt
        )
    }

    /// Create entity from domain model
    static func fromDomainModel(_ model: Alternative) -> AlternativeEntity {
        AlternativeEntity(
            id: model.id,
            title: model.title,
            description: model.description,
            icon: model.icon,
            timesChosen: model.timesChosen,
            createdAt: model.createdAt,
            updatedAt: model.updatedAt
        )
    }

    /// Update entity from domain model
    func update(from model: Alternative) {
        self.title = model.title
        self.desc = model.description
        self.icon = model.icon
        self.timesChosen = model.timesChosen
        self.updatedAt = Date()
    }
}
