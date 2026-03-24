//
//  BlockedAppsViewModel.swift
//  TIRD
//
//  View model for managing blocked apps.
//

import Combine
import Foundation
import FamilyControls
import ManagedSettings

@MainActor
final class BlockedAppsViewModel: ObservableObject {
    @Published var blockedApps: [DistractingApp] = []
    @Published var isLoading = false
    @Published var error: String?
    @Published var familyActivitySelection = FamilyActivitySelection()

    private let repository: AppBlockingRepository

    init(repository: AppBlockingRepository) {
        self.repository = repository
    }

    // MARK: - Data Loading

    func loadBlockedApps() async {
        isLoading = true
        error = nil

        do {
            blockedApps = try await repository.fetchAll()

            // Populate FamilyActivitySelection with current apps
            updateFamilyActivitySelection()
        } catch {
            self.error = "Failed to load blocked apps"
            AppLogger.logError(error, category: "BlockedApps")
        }

        isLoading = false
    }

    private func updateFamilyActivitySelection() {
        var tokens = Set<ApplicationToken>()

        for app in blockedApps where app.isBlocked {
            if let token = try? JSONDecoder().decode(ApplicationToken.self, from: app.applicationTokenData) {
                tokens.insert(token)
            }
        }

        familyActivitySelection.applicationTokens = tokens
    }

    // MARK: - App Management

    func saveSelection() async {
        isLoading = true
        error = nil

        do {
            // Get currently selected tokens
            let selectedTokens = familyActivitySelection.applicationTokens

            // Remove apps that are no longer selected
            let currentTokens = Set(blockedApps.compactMap { app in
                try? JSONDecoder().decode(ApplicationToken.self, from: app.applicationTokenData)
            })

            let tokensToRemove = currentTokens.subtracting(selectedTokens)
            for token in tokensToRemove {
                if let app = blockedApps.first(where: { appModel in
                    guard let appToken = try? JSONDecoder().decode(ApplicationToken.self, from: appModel.applicationTokenData) else {
                        return false
                    }
                    return appToken == token
                }) {
                    try await repository.removeApp(id: app.id)
                }
            }

            // Add newly selected apps
            let tokensToAdd = selectedTokens.subtracting(currentTokens)
            for token in tokensToAdd {
                let tokenData = try JSONEncoder().encode(token)
                let app = DistractingApp(
                    appName: "Unknown App",
                    applicationTokenData: tokenData,
                    isBlocked: true
                )
                try await repository.addApp(app)
            }

            await loadBlockedApps()
        } catch {
            self.error = "Failed to update blocked apps"
            AppLogger.logError(error, category: "BlockedApps")
        }

        isLoading = false
    }

    func toggleBlocking(for app: DistractingApp) async {
        error = nil

        do {
            try await repository.toggleBlocking(id: app.id)
            await loadBlockedApps()
        } catch {
            self.error = "Failed to toggle blocking"
            AppLogger.logError(error, category: "BlockedApps")
        }
    }

    func removeApp(id: UUID) async {
        error = nil

        do {
            try await repository.removeApp(id: id)
            await loadBlockedApps()
        } catch {
            self.error = "Failed to remove app"
            AppLogger.logError(error, category: "BlockedApps")
        }
    }

    // MARK: - Computed Properties

    var hasBlockedApps: Bool {
        !blockedApps.isEmpty
    }

    var activeBlockedAppsCount: Int {
        blockedApps.filter { $0.isBlocked }.count
    }
}
