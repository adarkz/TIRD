//
//  MainTabView.swift
//  TIRD
//
//  Main tab container for the app.
//

import SwiftUI
import SwiftData

struct MainTabView: View {
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        TabView {
            alternativesTab
                .tabItem {
                    Label("Alternatives", systemImage: "list.bullet")
                }

            blockedAppsTab
                .tabItem {
                    Label("Blocked Apps", systemImage: "app.badge")
                }

            settingsTab
                .tabItem {
                    Label("Settings", systemImage: "gear")
                }
        }
    }

    // MARK: - Tabs

    private var alternativesTab: some View {
        let alternativeRepo = SwiftDataAlternativeRepository(modelContext: modelContext)
        let logRepo = SwiftDataActivityLogRepository(modelContext: modelContext)
        let viewModel = AlternativesViewModel(
            repository: alternativeRepo,
            activityLogRepository: logRepo
        )
        return AlternativesListView(viewModel: viewModel)
    }

    private var blockedAppsTab: some View {
        let managedSettings = ManagedSettingsManagerFactory.create()
        let repo = SwiftDataAppBlockingRepository(
            modelContext: modelContext,
            managedSettingsManager: managedSettings
        )
        let viewModel = BlockedAppsViewModel(repository: repo)
        return BlockedAppsView(viewModel: viewModel)
    }

    private var settingsTab: some View {
        let alternativeRepo = SwiftDataAlternativeRepository(modelContext: modelContext)
        let managedSettings = ManagedSettingsManagerFactory.create()
        let appBlockingRepo = SwiftDataAppBlockingRepository(
            modelContext: modelContext,
            managedSettingsManager: managedSettings
        )
        let logRepo = SwiftDataActivityLogRepository(modelContext: modelContext)

        let viewModel = SettingsViewModel(
            alternativeRepository: alternativeRepo,
            appBlockingRepository: appBlockingRepo,
            activityLogRepository: logRepo
        )
        return SettingsView(viewModel: viewModel)
    }
}

#Preview {
    let container = try! ModelContainer.createPreviewContainer()

    return MainTabView()
        .modelContainer(container)
}
