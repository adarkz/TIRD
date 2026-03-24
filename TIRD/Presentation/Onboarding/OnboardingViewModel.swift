//
//  OnboardingViewModel.swift
//  TIRD
//
//  View model for managing onboarding flow state and logic.
//

import Foundation
import FamilyControls

@MainActor
final class OnboardingViewModel: ObservableObject {
    @Published var currentStep: OnboardingStep = .welcome
    @Published var isLoading = false
    @Published var error: String?
    @Published var familyActivitySelection = FamilyActivitySelection()
    @Published var tempAlternatives: [Alternative] = []

    private let familyControlsManager: FamilyControlsManager
    private let alternativeRepository: AlternativeRepository
    private let appBlockingRepository: AppBlockingRepository

    enum OnboardingStep {
        case welcome
        case permissions
        case addAlternatives
        case selectApps
        case complete
    }

    init(
        familyControlsManager: FamilyControlsManager = .shared,
        alternativeRepository: AlternativeRepository,
        appBlockingRepository: AppBlockingRepository
    ) {
        self.familyControlsManager = familyControlsManager
        self.alternativeRepository = alternativeRepository
        self.appBlockingRepository = appBlockingRepository
    }

    // MARK: - Navigation

    func nextStep() {
        switch currentStep {
        case .welcome:
            currentStep = .permissions
        case .permissions:
            currentStep = .addAlternatives
        case .addAlternatives:
            currentStep = .selectApps
        case .selectApps:
            currentStep = .complete
        case .complete:
            break
        }
    }

    func previousStep() {
        switch currentStep {
        case .welcome:
            break
        case .permissions:
            currentStep = .welcome
        case .addAlternatives:
            currentStep = .permissions
        case .selectApps:
            currentStep = .addAlternatives
        case .complete:
            currentStep = .selectApps
        }
    }

    // MARK: - Permissions

    func requestPermissions() async {
        isLoading = true
        error = nil

        do {
            try await familyControlsManager.requestAuthorization()
            nextStep()
        } catch {
            self.error = "Failed to get permissions. Please try again."
            AppLogger.logError(error, category: "Onboarding")
        }

        isLoading = false
    }

    // MARK: - Alternatives

    func addTemporaryAlternative(_ alternative: Alternative) {
        tempAlternatives.append(alternative)
    }

    func removeTemporaryAlternative(id: UUID) {
        tempAlternatives.removeAll { $0.id == id }
    }

    func saveAlternatives() async {
        isLoading = true
        error = nil

        do {
            for alternative in tempAlternatives {
                try await alternativeRepository.create(alternative)
            }
            nextStep()
        } catch {
            self.error = "Failed to save alternatives. Please try again."
            AppLogger.logError(error, category: "Onboarding")
        }

        isLoading = false
    }

    var canProceedFromAlternatives: Bool {
        tempAlternatives.count >= 3
    }

    // MARK: - App Selection

    func saveSelectedApps() async {
        isLoading = true
        error = nil

        do {
            // Convert FamilyActivitySelection to DistractingApp models
            let apps = try await convertSelectionToApps()

            // Save each app
            for app in apps {
                try await appBlockingRepository.addApp(app)
            }

            // Complete onboarding
            completeOnboarding()
        } catch {
            self.error = "Failed to save blocked apps. Please try again."
            AppLogger.logError(error, category: "Onboarding")
        }

        isLoading = false
    }

    private func convertSelectionToApps() async throws -> [DistractingApp] {
        var apps: [DistractingApp] = []

        // Convert application tokens to DistractingApp models
        for token in familyActivitySelection.applicationTokens {
            // Encode the token
            let tokenData = try JSONEncoder().encode(token)

            // Create DistractingApp (name will be fetched later or shown as bundle ID)
            let app = DistractingApp(
                appName: token.localizedDisplayName ?? "Unknown App",
                applicationTokenData: tokenData,
                isBlocked: true
            )
            apps.append(app)
        }

        return apps
    }

    var canProceedFromAppSelection: Bool {
        !familyActivitySelection.applicationTokens.isEmpty
    }

    // MARK: - Completion

    private func completeOnboarding() {
        UserDefaults.appGroup?.set(true, forKey: UserDefaultsKeys.hasCompletedOnboarding)
        UserDefaults.appGroup?.set(true, forKey: UserDefaultsKeys.isBlockingEnabled)
        nextStep()
    }

    func skipOnboarding() {
        completeOnboarding()
    }
}
