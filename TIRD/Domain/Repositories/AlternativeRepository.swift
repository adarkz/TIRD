//
//  AlternativeRepository.swift
//  TIRD
//
//  Repository protocol for managing Alternative data.
//

import Foundation

/// Protocol defining operations for Alternative persistence
protocol AlternativeRepository {
    /// Fetch all alternatives
    func fetchAll() async throws -> [Alternative]

    /// Fetch a specific alternative by ID
    func fetch(id: UUID) async throws -> Alternative?

    /// Create a new alternative
    func create(_ alternative: Alternative) async throws

    /// Update an existing alternative
    func update(_ alternative: Alternative) async throws

    /// Delete an alternative
    func delete(id: UUID) async throws

    /// Increment the times chosen counter for an alternative
    func incrementTimesChosen(id: UUID) async throws
}
