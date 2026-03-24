//
//  AddAlternativesStepView.swift
//  TIRD
//
//  Screen for adding alternative activities during onboarding.
//

import SwiftUI
import SwiftData

struct AddAlternativesStepView: View {
    @ObservedObject var viewModel: OnboardingViewModel
    @State private var showingAddSheet = false

    var body: some View {
        VStack(spacing: 24) {
            // Header
            VStack(spacing: 12) {
                Text("Define Your Alternatives")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .multilineTextAlignment(.center)

                Text("What would you rather do instead of scrolling? Add at least 3 activities.")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            .padding(.top)

            // Alternatives list
            if viewModel.tempAlternatives.isEmpty {
                EmptyAlternativesView()
            } else {
                List {
                    ForEach(viewModel.tempAlternatives) { alternative in
                        AlternativeRowView(alternative: alternative)
                    }
                    .onDelete { indexSet in
                        for index in indexSet {
                            let alternative = viewModel.tempAlternatives[index]
                            viewModel.removeTemporaryAlternative(id: alternative.id)
                        }
                    }
                }
                .listStyle(.plain)
            }

            // Add button
            Button(action: { showingAddSheet = true }) {
                Label("Add Alternative", systemImage: "plus.circle.fill")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.green)
                    .cornerRadius(12)
            }
            .padding(.horizontal)

            // Progress indicator
            Text("\(viewModel.tempAlternatives.count) of 3+ alternatives added")
                .font(.caption)
                .foregroundStyle(.secondary)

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
                        await viewModel.saveAlternatives()
                    }
                }) {
                    Text("Continue")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(viewModel.canProceedFromAlternatives ? Color.blue : Color.gray)
                        .cornerRadius(12)
                }
                .disabled(!viewModel.canProceedFromAlternatives)
            }
            .padding(.horizontal)
            .padding(.bottom)
        }
        .sheet(isPresented: $showingAddSheet) {
            AddAlternativeSheetView { alternative in
                viewModel.addTemporaryAlternative(alternative)
            }
        }
    }
}

// MARK: - Empty State
struct EmptyAlternativesView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "tray")
                .font(.system(size: 50))
                .foregroundStyle(.gray)

            Text("No alternatives yet")
                .font(.headline)
                .foregroundStyle(.secondary)

            Text("Tap the button below to add your first alternative activity")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
        .frame(maxHeight: .infinity)
    }
}

// MARK: - Alternative Row
struct AlternativeRowView: View {
    let alternative: Alternative

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: alternative.icon)
                .font(.title2)
                .foregroundStyle(.blue)
                .frame(width: 32)

            VStack(alignment: .leading, spacing: 4) {
                Text(alternative.title)
                    .font(.headline)
                if !alternative.description.isEmpty {
                    Text(alternative.description)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Add Alternative Sheet
struct AddAlternativeSheetView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var description = ""
    @State private var selectedIcon = "star.fill"

    let onSave: (Alternative) -> Void

    let commonIcons = [
        "figure.walk", "book.fill", "heart.fill", "leaf.fill",
        "bicycle", "dumbbell.fill", "phone.fill", "paintbrush.fill",
        "music.note", "cup.and.saucer.fill", "person.2.fill", "camera.fill"
    ]

    var body: some View {
        NavigationStack {
            Form {
                Section("Activity") {
                    TextField("Title", text: $title)
                    TextField("Description (optional)", text: $description)
                }

                Section("Icon") {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 50))], spacing: 16) {
                        ForEach(commonIcons, id: \.self) { icon in
                            Button(action: { selectedIcon = icon }) {
                                Image(systemName: icon)
                                    .font(.title2)
                                    .foregroundStyle(selectedIcon == icon ? .blue : .gray)
                                    .frame(width: 50, height: 50)
                                    .background(
                                        RoundedRectangle(cornerRadius: 8)
                                            .fill(selectedIcon == icon ? Color.blue.opacity(0.1) : Color(.systemGray6))
                                    )
                            }
                        }
                    }
                }
            }
            .navigationTitle("Add Alternative")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let alternative = Alternative(
                            title: title,
                            description: description,
                            icon: selectedIcon
                        )
                        onSave(alternative)
                        dismiss()
                    }
                    .disabled(title.isEmpty)
                }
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

    let viewModel = {
        let vm = OnboardingViewModel(alternativeRepository: alternativeRepo, appBlockingRepository: appBlockingRepo)
        vm.currentStep = .addAlternatives
        vm.tempAlternatives = [
            Alternative(title: "Go for a walk", description: "10 minute walk", icon: "figure.walk"),
            Alternative(title: "Read a book", description: "15 minutes", icon: "book.fill")
        ]
        return vm
    }()

    AddAlternativesStepView(viewModel: viewModel)
}
