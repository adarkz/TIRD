//
//  Alternative.swift
//  TIRD
//
//  Domain model representing an alternative activity that users can do instead of using distracting apps.
//

import Foundation

/// An alternative activity that users can choose when a blocked app is intercepted
struct Alternative: Identifiable, Codable, Hashable {
    /// Unique identifier for the alternative
    let id: UUID

    /// Short title for the alternative (e.g., "Go for a walk")
    var title: String

    /// Optional detailed description (e.g., "10 minute walk outside")
    var description: String

    /// SF Symbol name for the icon (e.g., "figure.walk")
    var icon: String

    /// Number of times this alternative has been chosen by the user
    var timesChosen: Int

    /// When this alternative was created
    let createdAt: Date

    /// When this alternative was last updated
    var updatedAt: Date

    /// Initializer with sensible defaults
    init(
        id: UUID = UUID(),
        title: String,
        description: String = "",
        icon: String = "star.fill",
        timesChosen: Int = 0,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.description = description
        self.icon = icon
        self.timesChosen = timesChosen
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    /// Increment the times chosen counter
    mutating func incrementTimesChosen() {
        timesChosen += 1
        updatedAt = Date()
    }
}

// MARK: - Sample Data for Previews
extension Alternative {
    static let sampleAlternatives: [Alternative] = [
        Alternative(
            title: "Go for a walk",
            description: "Take a 10 minute walk outside",
            icon: "figure.walk",
            timesChosen: 12
        ),
        Alternative(
            title: "Read a book",
            description: "Read for 15 minutes",
            icon: "book.fill",
            timesChosen: 8
        ),
        Alternative(
            title: "Meditate",
            description: "5 minute breathing exercise",
            icon: "heart.fill",
            timesChosen: 15
        ),
        Alternative(
            title: "Do pushups",
            description: "Quick set of 20 pushups",
            icon: "figure.strengthtraining.traditional",
            timesChosen: 5
        ),
        Alternative(
            title: "Call a friend",
            description: "Check in with someone you care about",
            icon: "phone.fill",
            timesChosen: 3
        )
    ]
}
