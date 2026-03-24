//
//  ActivityLogRepository.swift
//  TIRD
//
//  Repository protocol for managing activity logs.
//

import Foundation

/// Protocol defining operations for activity log persistence
protocol ActivityLogRepository {
    /// Log an activity
    func log(_ activity: ActivityLog) async throws

    /// Fetch all logs
    func fetchAll() async throws -> [ActivityLog]

    /// Fetch logs for a specific date range
    func fetch(from startDate: Date, to endDate: Date) async throws -> [ActivityLog]

    /// Fetch logs for a specific app
    func fetch(forApp appName: String) async throws -> [ActivityLog]

    /// Delete all logs (for clearing data)
    func deleteAll() async throws

    /// Get count of logs by action type
    func getCount(for action: ActivityAction) async throws -> Int
}
