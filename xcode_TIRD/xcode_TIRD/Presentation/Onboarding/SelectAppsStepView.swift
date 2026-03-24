//
//  SelectAppsStepView.swift
//  TIRD
//
//  Screen for selecting apps to block using FamilyActivityPicker.
//

import SwiftData
import SwiftUI
import FamilyControls

struct SelectAppsStepView: View {
    @ObservedObject var viewModel: OnboardingViewModel

    var body: some View {
        VStack(spacing: 24) {
            // Header
            VStack(spacing: 12) {
                Text("Choose Apps to Block")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .multilineTextAlignment(.center)

                Text("Select the apps that distract you. When you try to open them, you'll see your alternatives list.")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            .padding(.top)

            // Family Activity Picker
            FamilyActivityPicker(selection: $viewModel.familyActivitySelection)
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            // Selected count
            if !viewModel.familyActivitySelection.applicationTokens.isEmpty {
                Text("\(viewModel.familyActivitySelection.applicationTokens.count) apps selected")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            // Error message
            if let error = viewModel.error {
                Text(error)
                    .font(.callout)
                    .foregroundStyle(.red)
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.red.opacity(0.1))
                    )
                    .padding(.horizontal)
            }

            // Navigation buttons
            HStack(spacing: 12) {
                Button(action: { viewModel.previousStep() }) {
                    Text("Back")
                        .font(.headline)
                        .foregroundColor(.blue)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                }

                Button(action: {
                    Task {
                        await viewModel.saveSelectedApps()
                    }
                }) {
                    Text("Finish")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(viewModel.canProceedFromAppSelection ? Color.blue : Color.gray)
                        .cornerRadius(12)
                }
                .disabled(!viewModel.canProceedFromAppSelection)
            }
            .padding(.horizontal)
            .padding(.bottom)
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

    let viewModel = {
        let vm = OnboardingViewModel(alternativeRepository: alternativeRepo, appBlockingRepository: appBlockingRepo)
        vm.currentStep = .selectApps
        return vm
    }()

    SelectAppsStepView(viewModel: viewModel)
}
