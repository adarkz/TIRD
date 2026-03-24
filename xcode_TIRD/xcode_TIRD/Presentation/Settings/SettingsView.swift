//
//  SettingsView.swift
//  TIRD
//
//  Settings and preferences screen.
//

import SwiftUI
import SwiftData

struct SettingsView: View {
    @StateObject private var viewModel: SettingsViewModel

    init(viewModel: SettingsViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            List {
                // Blocking Status
                Section {
                    Toggle(isOn: $viewModel.isBlockingEnabled) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Enable Blocking")
                                .font(.body)
                            Text(viewModel.isBlockingEnabled ? "Apps are being blocked" : "Blocking is paused")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .onChange(of: viewModel.isBlockingEnabled) { _, newValue in
                        Task {
                            await viewModel.toggleBlocking(enabled: newValue)
                        }
                    }
                } footer: {
                    Text("When disabled, blocked apps will be accessible normally")
                }

                // Authorization Status
                Section(
                    header: Text("Screen Time Permission"),
                    footer: Text("TIRD requires Screen Time permission to block apps")
                ) {
                    HStack {
                        Text("Status")
                        Spacer()
                        Text(viewModel.authorizationStatusText)
                            .foregroundStyle(viewModel.isAuthorized ? .green : .red)
                    }

                    if !viewModel.isAuthorized {
                        Button("Open Settings") {
                            viewModel.openSystemSettings()
                        }
                    }
                }

                // Statistics
                Section("Statistics") {
                    HStack {
                        Text("Alternatives")
                        Spacer()
                        Text("\(viewModel.alternativesCount)")
                            .foregroundStyle(.secondary)
                    }

                    HStack {
                        Text("Blocked Apps")
                        Spacer()
                        Text("\(viewModel.blockedAppsCount)")
                            .foregroundStyle(.secondary)
                    }

                    HStack {
                        Text("Times Chose Alternative")
                        Spacer()
                        Text("\(viewModel.timesChoseAlternative)")
                            .foregroundStyle(.secondary)
                    }

                    HStack {
                        Text("Times Bypassed")
                        Spacer()
                        Text("\(viewModel.timesBypassed)")
                            .foregroundStyle(.secondary)
                    }
                }

                // Data Management
                Section(
                    header: Text("Data"),
                    footer: Text("This will delete all alternatives, blocked apps, and activity logs")
                ) {
                    Button(role: .destructive) {
                        viewModel.showingClearDataAlert = true
                    } label: {
                        Text("Clear All Data")
                    }
                }

                // About
                Section("About") {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text(viewModel.appVersion)
                            .foregroundStyle(.secondary)
                    }

                    Link(destination: URL(string: "https://github.com/yourusername/tird")!) {
                        HStack {
                            Text("Privacy Policy")
                            Spacer()
                            Image(systemName: "arrow.up.right")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }

                    Link(destination: URL(string: "https://github.com/yourusername/tird")!) {
                        HStack {
                            Text("GitHub Repository")
                            Spacer()
                            Image(systemName: "arrow.up.right")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                // Philosophy
                Section {
                    Text("You control your devices. Your devices should not control you.")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                }
                .listRowBackground(Color.clear)
            }
            .navigationTitle("Settings")
            .alert("Clear All Data", isPresented: $viewModel.showingClearDataAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Clear", role: .destructive) {
                    Task {
                        await viewModel.clearAllData()
                    }
                }
            } message: {
                Text("This will permanently delete all your alternatives, blocked apps, and activity logs. This action cannot be undone.")
            }
            .overlay {
                if let error = viewModel.error {
                    ErrorBanner(message: error)
                }
            }
            .task {
                await viewModel.loadData()
            }
        }
    }
}

#Preview {
    let container = try! ModelContainer.createPreviewContainer()
    let context = container.mainContext

    let alternativeRepo = SwiftDataAlternativeRepository(modelContext: context)
    let managedSettings = ManagedSettingsManagerFactory.create()
    let appBlockingRepo = SwiftDataAppBlockingRepository(
        modelContext: context,
        managedSettingsManager: managedSettings
    )
    let activityLogRepo = SwiftDataActivityLogRepository(modelContext: context)

    let viewModel = SettingsViewModel(
        alternativeRepository: alternativeRepo,
        appBlockingRepository: appBlockingRepo,
        activityLogRepository: activityLogRepo
    )

    SettingsView(viewModel: viewModel)
}
