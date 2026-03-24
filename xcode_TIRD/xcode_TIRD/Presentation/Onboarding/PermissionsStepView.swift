//
//  PermissionsStepView.swift
//  TIRD
//
//  Screen for requesting Family Controls permissions.
//

import SwiftData
import SwiftUI

struct PermissionsStepView: View {
    @ObservedObject var viewModel: OnboardingViewModel

    var body: some View {
        VStack(spacing: 32) {
            Spacer()

            // Icon
            Image(systemName: "lock.shield.fill")
                .font(.system(size: 70))
                .foregroundStyle(.blue)

            // Title
            Text("Enable Screen Time")
                .font(.largeTitle)
                .fontWeight(.bold)

            // Explanation
            VStack(alignment: .leading, spacing: 16) {
                Text("To block distracting apps, TIRD needs access to Screen Time controls.")
                    .font(.body)

                Text("This permission allows TIRD to:")
                    .font(.headline)
                    .padding(.top, 8)

                PermissionDetail(text: "Show you a list of apps to block")
                PermissionDetail(text: "Display reminders when you open blocked apps")
                PermissionDetail(text: "Track your choices (stored locally)")

                Text("Your privacy is protected:")
                    .font(.headline)
                    .padding(.top, 8)

                PermissionDetail(text: "All data stays on your device")
                PermissionDetail(text: "No data is sent to servers")
                PermissionDetail(text: "You can revoke access anytime in Settings")
            }
            .padding(.horizontal)

            Spacer()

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

            // Buttons
            VStack(spacing: 12) {
                Button(action: {
                    Task {
                        await viewModel.requestPermissions()
                    }
                }) {
                    Text("Enable Screen Time")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .cornerRadius(12)
                }

                Button(action: { viewModel.previousStep() }) {
                    Text("Back")
                        .font(.headline)
                        .foregroundColor(.blue)
                }
            }
            .padding(.horizontal)
            .padding(.bottom)
        }
    }
}

// MARK: - Permission Detail
struct PermissionDetail: View {
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(.green)
            Text(text)
                .font(.subheadline)
            Spacer()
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
        vm.currentStep = .permissions
        return vm
    }()

    PermissionsStepView(viewModel: viewModel)
}
