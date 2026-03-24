//
//  OnboardingView.swift
//  TIRD
//
//  Main container for the onboarding flow.
//

import SwiftUI
import SwiftData

struct OnboardingView: View {
    @StateObject private var viewModel: OnboardingViewModel
    @Environment(\.dismiss) private var dismiss

    init(viewModel: OnboardingViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            Group {
                switch viewModel.currentStep {
                case .welcome:
                    WelcomeStepView(viewModel: viewModel)
                case .permissions:
                    PermissionsStepView(viewModel: viewModel)
                case .addAlternatives:
                    AddAlternativesStepView(viewModel: viewModel)
                case .selectApps:
                    SelectAppsStepView(viewModel: viewModel)
                case .complete:
                    CompleteStepView()
                        .onAppear {
                            // Dismiss after a brief delay
                            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                                dismiss()
                            }
                        }
                }
            }
            .overlay {
                if viewModel.isLoading {
                    LoadingOverlay()
                }
            }
        }
    }
}

// MARK: - Loading Overlay
struct LoadingOverlay: View {
    var body: some View {
        ZStack {
            Color.black.opacity(0.4)
                .ignoresSafeArea()

            VStack(spacing: 16) {
                ProgressView()
                    .scaleEffect(1.5)
                Text("Please wait...")
                    .font(.headline)
            }
            .padding(32)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(.systemBackground))
            )
        }
    }
}

// MARK: - Preview
#Preview {
    let container = try! ModelContainer.createPreviewContainer()
    let context = container.mainContext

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

    OnboardingView(viewModel: viewModel)
}
