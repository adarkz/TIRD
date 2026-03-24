//
//  URLSchemeHandler.swift
//  TIRD
//
//  Handler for deep links from app extensions.
//

import Combine
import Foundation
import SwiftUI

/// Enum representing deep link destinations
enum DeepLink: Equatable {
    case chooseAlternative
    case alternativeSelected(UUID)
    case settings
    case blockedApps

    /// Parse a URL into a DeepLink
    static func parse(_ url: URL) -> DeepLink? {
        guard url.scheme == "tird" else { return nil }

        switch url.host {
        case "choose-alternative":
            return .chooseAlternative

        case "alternative-selected":
            // Extract alternative ID from query parameters
            if let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
               let queryItems = components.queryItems,
               let idString = queryItems.first(where: { $0.name == "id" })?.value,
               let id = UUID(uuidString: idString) {
                return .alternativeSelected(id)
            }
            return nil

        case "settings":
            return .settings

        case "blocked-apps":
            return .blockedApps

        default:
            return nil
        }
    }

    /// Create URL for this deep link
    func toURL() -> URL? {
        switch self {
        case .chooseAlternative:
            return URL(string: "tird://choose-alternative")

        case .alternativeSelected(let id):
            return URL(string: "tird://alternative-selected?id=\(id.uuidString)")

        case .settings:
            return URL(string: "tird://settings")

        case .blockedApps:
            return URL(string: "tird://blocked-apps")
        }
    }
}

/// Observable object for managing deep link navigation
@MainActor
final class DeepLinkHandler: ObservableObject {
    @Published var activeDeepLink: DeepLink?

    func handle(_ url: URL) {
        AppLogger.log("Handling deep link: \(url.absoluteString)")

        if let deepLink = DeepLink.parse(url) {
            activeDeepLink = deepLink
            AppLogger.log("Parsed deep link: \(deepLink)")
        } else {
            AppLogger.log("Failed to parse deep link")
        }
    }

    func clearActiveDeepLink() {
        activeDeepLink = nil
    }
}
