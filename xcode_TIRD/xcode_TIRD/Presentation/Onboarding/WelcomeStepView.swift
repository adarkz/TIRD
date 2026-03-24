//
//  WelcomeStepView.swift
//  TIRD
//
//  Welcome screen for onboarding.
//

import SwiftData
import SwiftUI

struct WelcomeStepView: View {
    @ObservedObject var viewModel: OnboardingViewModel

    var body: some View {
        VStack(spacing: 32) {
            Spacer()

            // Logo/Icon
            Image(systemName: "hand.raised.fill")
                .font(.system(size: 80))
                .foregroundStyle(.blue)

            // Title
            Text("Welcome to TIRD")
                .font(.largeTitle)
                .fontWeight(.bold)

            // Subtitle
            Text("Things I'd Rather Do")
                .font(.title3)
                .foregroundStyle(.secondary)

            // Description
            VStack(alignment: .leading, spacing: 16) {
                FeatureRow(
                    icon: "app.badge.checkmark",
                    title: "Block Distractions",
                    description: "Choose which apps distract you"
                )

                FeatureRow(
                    icon: "list.bullet",
                    title: "Define Alternatives",
                    description: "Create a list of better activities"
                )

                FeatureRow(
                    icon: "lightbulb.fill",
                    title: "Make Better Choices",
                    description: "Get reminded when you're about to procrastinate"
                )
            }
            .padding(.horizontal)

            Spacer()

            // Philosophy
            Text("You control your devices.\nYour devices should not control you.")
                .font(.callout)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            // Continue button
            Button(action: { viewModel.nextStep() }) {
                Text("Get Started")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .cornerRadius(12)
            }
            .padding(.horizontal)
            .padding(.bottom)
        }
    }
}

// MARK: - Feature Row
struct FeatureRow: View {
    let icon: String
    let title: String
    let description: String

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(.blue)
                .frame(width: 32)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                Text(description)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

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

    let viewModel = OnboardingViewModel(
        alternativeRepository: alternativeRepo,
        appBlockingRepository: appBlockingRepo
    )

    WelcomeStepView(viewModel: viewModel)
}
