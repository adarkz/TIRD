//
//  TIRDApp.swift
//  TIRD
//
//  Main app entry point.
//

import SwiftUI
import SwiftData

@main
struct TIRDApp: App {
    // Model container for SwiftData
    let modelContainer: ModelContainer

    // Deep link handler
    @StateObject private var deepLinkHandler = DeepLinkHandler()

    // Scene phase to detect foreground transitions
    @Environment(\.scenePhase) private var scenePhase

    // Track if onboarding has been completed
    @State private var hasCompletedOnboarding = UserDefaults.appGroup?.bool(forKey: UserDefaultsKeys.hasCompletedOnboarding) ?? false

    init() {
        // Initialize model container
        do {
            self.modelContainer = try ModelContainer.createSharedContainer()
            AppLogger.log("Model container initialized successfully")
        } catch {
            fatalError("Failed to create model container: \(error)")
        }

        // Check authorization status on launch
        Task { @MainActor in
            FamilyControlsManager.shared.checkAuthorizationStatus()
        }
    }

    var body: some Scene {
        WindowGroup {
            contentView
                .modelContainer(modelContainer)
                .environmentObject(deepLinkHandler)
                .onOpenURL { url in
                    deepLinkHandler.handle(url)
                }
                .onChange(of: scenePhase) { _, phase in
                    if phase == .active {
                        checkPendingAlternativeRequest()
                    }
                }
                .onAppear {
                    // Update onboarding status
                    hasCompletedOnboarding = UserDefaults.appGroup?.bool(forKey: UserDefaultsKeys.hasCompletedOnboarding) ?? false
                }
                .onChange(of: UserDefaults.appGroup?.bool(forKey: UserDefaultsKeys.hasCompletedOnboarding)) { _, newValue in
                    hasCompletedOnboarding = newValue ?? false
                }
        }
    }

    @ViewBuilder
    private var contentView: some View {
        if hasCompletedOnboarding {
            MainTabView()
                .overlay {
                    // Handle deep links
                    if let deepLink = deepLinkHandler.activeDeepLink {
                        deepLinkOverlay(for: deepLink)
                    }
                }
        } else {
            onboardingView
        }
    }

    private var onboardingView: some View {
        let context = modelContainer.mainContext
        let alternativeRepo = SwiftDataAlternativeRepository(modelContext: context)
        let managedSettings = ManagedSettingsManagerFactory.create()
        let appBlockingRepo = SwiftDataAppBlockingRepository(
            modelContext: context,
            managedSettingsManager: managedSettings
        )

        let viewModel = OnboardingViewModel(
            alternativeRepository: alternativeRepo,
            appBlockingRepository: appBlockingRepo
        )

        return OnboardingView(viewModel: viewModel)
    }

    @ViewBuilder
    private func deepLinkOverlay(for deepLink: DeepLink) -> some View {
        switch deepLink {
        case .chooseAlternative:
            // Show alternatives list in a sheet
            let context = modelContainer.mainContext
            let alternativeRepo = SwiftDataAlternativeRepository(modelContext: context)
            let logRepo = SwiftDataActivityLogRepository(modelContext: context)
            let viewModel = AlternativesViewModel(
                repository: alternativeRepo,
                activityLogRepository: logRepo
            )

            AlternativeSelectionSheet(
                viewModel: viewModel,
                onDismiss: {
                    deepLinkHandler.clearActiveDeepLink()
                }
            )

        case .alternativeSelected(let id):
            // Alternative was selected, handle it
            EmptyView()
                .onAppear {
                    handleAlternativeSelection(id: id)
                }

        case .settings, .blockedApps:
            // These are handled by tab selection, just clear the deep link
            EmptyView()
                .onAppear {
                    deepLinkHandler.clearActiveDeepLink()
                }
        }
    }

    private func checkPendingAlternativeRequest() {
        let defaults = UserDefaults(suiteName: "group.com.tird.app")
        guard defaults?.bool(forKey: "shared.pendingAlternativeRequest") == true else { return }
        defaults?.removeObject(forKey: "shared.pendingAlternativeRequest")
        defaults?.removeObject(forKey: "shared.pendingAlternativeRequestTime")
        defaults?.synchronize()
        if let url = URL(string: "tird://choose-alternative") {
            deepLinkHandler.handle(url)
        }
    }

    private func handleAlternativeSelection(id: UUID) {
        Task {
            let context = modelContainer.mainContext
            let appGroupComm = AppGroupCommunication()

            // Get the blocked app name
            guard let appName = appGroupComm.getLastBlockedAppName() else {
                deepLinkHandler.clearActiveDeepLink()
                return
            }

            // Log the selection
            let alternativeRepo = SwiftDataAlternativeRepository(modelContext: context)
            let logRepo = SwiftDataActivityLogRepository(modelContext: context)

            if let alternative = try? await alternativeRepo.fetch(id: id) {
                let viewModel = AlternativesViewModel(
                    repository: alternativeRepo,
                    activityLogRepository: logRepo
                )
                await viewModel.selectAlternative(alternative, forApp: appName)
            }

            deepLinkHandler.clearActiveDeepLink()
        }
    }
}

// MARK: - Alternative Selection Sheet
struct AlternativeSelectionSheet: View {
    @StateObject private var viewModel: AlternativesViewModel
    let onDismiss: () -> Void

    init(viewModel: AlternativesViewModel, onDismiss: @escaping () -> Void) {
        _viewModel = StateObject(wrappedValue: viewModel)
        self.onDismiss = onDismiss
    }

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.alternatives.isEmpty {
                    VStack(spacing: 16) {
                        Text("No alternatives yet")
                            .font(.headline)
                        Text("Add some alternatives in the app first")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                } else {
                    List(viewModel.alternatives) { alternative in
                        Button(action: {
                            Task {
                                let appGroupComm = AppGroupCommunication()
                                let appName = appGroupComm.getLastBlockedAppName() ?? "Unknown App"
                                await viewModel.selectAlternative(alternative, forApp: appName)
                                onDismiss()
                            }
                        }) {
                            AlternativeCard(alternative: alternative)
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Choose Alternative")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        onDismiss()
                    }
                }
            }
            .task {
                await viewModel.loadAlternatives()
            }
        }
    }
}
