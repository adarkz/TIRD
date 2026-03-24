//
//  BlockedAppsView.swift
//  TIRD
//
//  View for managing which apps are blocked.
//

import SwiftUI
import SwiftData
import FamilyControls

struct BlockedAppsView: View {
    @StateObject private var viewModel: BlockedAppsViewModel
    @State private var showingPicker = false

    init(viewModel: BlockedAppsViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading {
                    ProgressView()
                } else if !viewModel.hasBlockedApps {
                    EmptyBlockedAppsState(onAddTapped: { showingPicker = true })
                } else {
                    blockedAppsList
                }
            }
            .navigationTitle("Blocked Apps")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button(action: { showingPicker = true }) {
                        Label("Edit", systemImage: "pencil")
                    }
                }
            }
            .sheet(isPresented: $showingPicker) {
                FamilyActivityPickerSheet(
                    selection: $viewModel.familyActivitySelection,
                    onSave: {
                        Task {
                            await viewModel.saveSelection()
                        }
                    }
                )
            }
            .task {
                await viewModel.loadBlockedApps()
            }
            .overlay {
                if let error = viewModel.error {
                    ErrorBanner(message: error)
                }
            }
        }
    }

    private var blockedAppsList: some View {
        List {
            Section {
                Text("Blocking \(viewModel.activeBlockedAppsCount) of \(viewModel.blockedApps.count) apps")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Section("Blocked Apps") {
                ForEach(viewModel.blockedApps) { app in
                    BlockedAppRow(app: app) {
                        Task {
                            await viewModel.toggleBlocking(for: app)
                        }
                    }
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        Button(role: .destructive) {
                            Task {
                                await viewModel.removeApp(id: app.id)
                            }
                        } label: {
                            Label("Remove", systemImage: "trash")
                        }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
    }
}

// MARK: - Blocked App Row
struct BlockedAppRow: View {
    let app: DistractingApp
    let onToggle: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            // App icon placeholder
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.blue.opacity(0.1))
                    .frame(width: 44, height: 44)

                Image(systemName: "app.fill")
                    .foregroundStyle(.blue)
            }

            // App name
            Text(app.appName)
                .font(.body)

            Spacer()

            // Toggle
            Toggle("", isOn: Binding(
                get: { app.isBlocked },
                set: { _ in onToggle() }
            ))
            .labelsHidden()
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Empty State
struct EmptyBlockedAppsState: View {
    let onAddTapped: () -> Void

    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "app.badge.checkmark")
                .font(.system(size: 60))
                .foregroundStyle(.gray)

            VStack(spacing: 8) {
                Text("No Apps Blocked")
                    .font(.title2)
                    .fontWeight(.semibold)

                Text("Select apps that distract you to start taking control of your attention")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }

            Button(action: onAddTapped) {
                Label("Select Apps to Block", systemImage: "plus.app")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding()
                    .background(Color.blue)
                    .cornerRadius(12)
            }
        }
        .padding()
    }
}

// MARK: - Family Activity Picker Sheet
struct FamilyActivityPickerSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var selection: FamilyActivitySelection
    let onSave: () -> Void

    var body: some View {
        NavigationStack {
            FamilyActivityPicker(selection: $selection)
                .navigationTitle("Select Apps")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") { dismiss() }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Save") {
                            onSave()
                            dismiss()
                        }
                    }
                }
        }
    }
}

#Preview {
    let container = try! ModelContainer.createPreviewContainer()
    let context = container.mainContext

    let managedSettings = ManagedSettingsManagerFactory.create()
    let repo = SwiftDataAppBlockingRepository(
        modelContext: context,
        managedSettingsManager: managedSettings
    )

    let viewModel = BlockedAppsViewModel(repository: repo)

    BlockedAppsView(viewModel: viewModel)
}
