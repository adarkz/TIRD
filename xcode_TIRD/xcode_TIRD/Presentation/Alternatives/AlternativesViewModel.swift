//
//  AlternativesViewModel.swift
//  TIRD
//
//  View model for managing alternatives list.
//

import Combine
import Foundation

@MainActor
final class AlternativesViewModel: ObservableObject {
    @Published var alternatives: [Alternative] = []
    @Published var isLoading = false
    @Published var error: String?

    private let repository: AlternativeRepository
    private let activityLogRepository: ActivityLogRepository
    private let appGroupComm = AppGroupCommunication()

    init(
        repository: AlternativeRepository,
        activityLogRepository: ActivityLogRepository
    ) {
        self.repository = repository
        self.activityLogRepository = activityLogRepository
    }

    // MARK: - Data Loading

    func loadAlternatives() async {
        isLoading = true
        error = nil

        do {
            alternatives = try await repository.fetchAll()

            // Update App Group shared data for extensions
            appGroupComm.saveAlternativesList(alternatives)
        } catch {
            self.error = "Failed to load alternatives"
            AppLogger.logError(error, category: "Alternatives")
        }

        isLoading = false
    }

    // MARK: - CRUD Operations

    func addAlternative(_ alternative: Alternative) async {
        error = nil

        do {
            try await repository.create(alternative)
            await loadAlternatives()
        } catch {
            self.error = "Failed to add alternative"
            AppLogger.logError(error, category: "Alternatives")
        }
    }

    func updateAlternative(_ alternative: Alternative) async {
        error = nil

        do {
            try await repository.update(alternative)
            await loadAlternatives()
        } catch {
            self.error = "Failed to update alternative"
            AppLogger.logError(error, category: "Alternatives")
        }
    }

    func deleteAlternative(id: UUID) async {
        error = nil

        do {
            try await repository.delete(id: id)
            await loadAlternatives()
        } catch {
            self.error = "Failed to delete alternative"
            AppLogger.logError(error, category: "Alternatives")
        }
    }

    // MARK: - Selection

    func selectAlternative(_ alternative: Alternative, forApp appName: String) async {
        error = nil

        do {
            // Increment times chosen
            try await repository.incrementTimesChosen(id: alternative.id)

            // Log the activity
            let log = ActivityLog.choseAlternative(alternative, forApp: appName)
            try await activityLogRepository.log(log)

            // Save to App Group for extension to process
            appGroupComm.saveLastSelectedAlternative(id: alternative.id)

            await loadAlternatives()
        } catch {
            self.error = "Failed to record selection"
            AppLogger.logError(error, category: "Alternatives")
        }
    }

    // MARK: - Computed Properties

    var sortedByPopularity: [Alternative] {
        alternatives.sorted { $0.timesChosen > $1.timesChosen }
    }

    var hasAlternatives: Bool {
        !alternatives.isEmpty
    }
}
