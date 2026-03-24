//
//  AlternativesListView.swift
//  TIRD
//
//  Main view for displaying and managing alternatives.
//

import SwiftUI
import SwiftData

struct AlternativesListView: View {
    @StateObject private var viewModel: AlternativesViewModel
    @State private var showingAddSheet = false
    @State private var selectedAlternative: Alternative?

    init(viewModel: AlternativesViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading {
                    ProgressView()
                } else if !viewModel.hasAlternatives {
                    EmptyAlternativesState(onAddTapped: { showingAddSheet = true })
                } else {
                    alternativesList
                }
            }
            .navigationTitle("Alternatives")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button(action: { showingAddSheet = true }) {
                        Label("Add", systemImage: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddSheet) {
                AddAlternativeSheetView { alternative in
                    Task {
                        await viewModel.addAlternative(alternative)
                    }
                }
            }
            .sheet(item: $selectedAlternative) { alternative in
                EditAlternativeSheetView(alternative: alternative) { updated in
                    Task {
                        await viewModel.updateAlternative(updated)
                    }
                }
            }
            .task {
                await viewModel.loadAlternatives()
            }
            .overlay {
                if let error = viewModel.error {
                    ErrorBanner(message: error)
                }
            }
        }
    }

    private var alternativesList: some View {
        List {
            ForEach(viewModel.alternatives) { alternative in
                AlternativeCard(alternative: alternative)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        selectedAlternative = alternative
                    }
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        Button(role: .destructive) {
                            Task {
                                await viewModel.deleteAlternative(id: alternative.id)
                            }
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
            }
        }
        .listStyle(.plain)
    }
}

// MARK: - Alternative Card
struct AlternativeCard: View {
    let alternative: Alternative

    var body: some View {
        HStack(spacing: 16) {
            // Icon
            ZStack {
                Circle()
                    .fill(Color.blue.opacity(0.1))
                    .frame(width: 50, height: 50)

                Image(systemName: alternative.icon)
                    .font(.title2)
                    .foregroundStyle(.blue)
            }

            // Content
            VStack(alignment: .leading, spacing: 4) {
                Text(alternative.title)
                    .font(.headline)

                if !alternative.description.isEmpty {
                    Text(alternative.description)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }

                if alternative.timesChosen > 0 {
                    HStack(spacing: 4) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.caption)
                        Text("Chosen \(alternative.timesChosen) times")
                            .font(.caption)
                    }
                    .foregroundStyle(.green)
                    .padding(.top, 4)
                }
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .padding(.vertical, 8)
    }
}

// MARK: - Empty State
struct EmptyAlternativesState: View {
    let onAddTapped: () -> Void

    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "list.bullet.clipboard")
                .font(.system(size: 60))
                .foregroundStyle(.gray)

            VStack(spacing: 8) {
                Text("No Alternatives Yet")
                    .font(.title2)
                    .fontWeight(.semibold)

                Text("Add activities you'd rather do instead of scrolling")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }

            Button(action: onAddTapped) {
                Label("Add Your First Alternative", systemImage: "plus.circle.fill")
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

// MARK: - Edit Alternative Sheet
struct EditAlternativeSheetView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var title: String
    @State private var description: String
    @State private var selectedIcon: String

    let alternative: Alternative
    let onSave: (Alternative) -> Void

    let commonIcons = [
        "figure.walk", "book.fill", "heart.fill", "leaf.fill",
        "bicycle", "dumbbell.fill", "phone.fill", "paintbrush.fill",
        "music.note", "cup.and.saucer.fill", "person.2.fill", "camera.fill"
    ]

    init(alternative: Alternative, onSave: @escaping (Alternative) -> Void) {
        self.alternative = alternative
        self.onSave = onSave
        _title = State(initialValue: alternative.title)
        _description = State(initialValue: alternative.description)
        _selectedIcon = State(initialValue: alternative.icon)
    }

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

                if alternative.timesChosen > 0 {
                    Section("Statistics") {
                        HStack {
                            Text("Times Chosen")
                            Spacer()
                            Text("\(alternative.timesChosen)")
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("Edit Alternative")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        var updated = alternative
                        updated.title = title
                        updated.description = description
                        updated.icon = selectedIcon
                        onSave(updated)
                        dismiss()
                    }
                    .disabled(title.isEmpty)
                }
            }
        }
    }
}

// MARK: - Error Banner
struct ErrorBanner: View {
    let message: String

    var body: some View {
        VStack {
            Spacer()
            Text(message)
                .font(.callout)
                .foregroundStyle(.white)
                .padding()
                .background(Color.red)
                .cornerRadius(8)
                .padding()
        }
    }
}

#Preview {
    let container = try! ModelContainer.createPreviewContainer()
    let context = container.mainContext

    let alternativeRepo = SwiftDataAlternativeRepository(modelContext: context)
    let logRepo = SwiftDataActivityLogRepository(modelContext: context)

    let viewModel = AlternativesViewModel(
        repository: alternativeRepo,
        activityLogRepository: logRepo
    )

    AlternativesListView(viewModel: viewModel)
}
