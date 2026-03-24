//
//  ActivityLogEntity.swift
//  TIRD
//
//  SwiftData entity for persisting ActivityLog models.
//

import Foundation
import SwiftData

@Model
final class ActivityLogEntity {
    @Attribute(.unique) var id: UUID
    var actionRawValue: String
    var blockedAppName: String
    var alternativeId: UUID?
    var alternativeTitle: String?
    var timestamp: Date
    var context: String?

    init(
        id: UUID = UUID(),
        actionRawValue: String,
        blockedAppName: String,
        alternativeId: UUID? = nil,
        alternativeTitle: String? = nil,
        timestamp: Date = Date(),
        context: String? = nil
    ) {
        self.id = id
        self.actionRawValue = actionRawValue
        self.blockedAppName = blockedAppName
        self.alternativeId = alternativeId
        self.alternativeTitle = alternativeTitle
        self.timestamp = timestamp
        self.context = context
    }
}

// MARK: - Domain Model Conversion
extension ActivityLogEntity {
    /// Convert entity to domain model
    func toDomainModel() -> ActivityLog? {
        guard let action = ActivityAction(rawValue: actionRawValue) else {
            return nil
        }

        return ActivityLog(
            id: id,
            action: action,
            blockedAppName: blockedAppName,
            alternativeId: alternativeId,
            alternativeTitle: alternativeTitle,
            timestamp: timestamp,
            context: context
        )
    }

    /// Create entity from domain model
    static func fromDomainModel(_ model: ActivityLog) -> ActivityLogEntity {
        ActivityLogEntity(
            id: model.id,
            actionRawValue: model.action.rawValue,
            blockedAppName: model.blockedAppName,
            alternativeId: model.alternativeId,
            alternativeTitle: model.alternativeTitle,
            timestamp: model.timestamp,
            context: model.context
        )
    }
}
