//
//  ShieldActionExtension.swift
//  TIRDShieldAction
//
//  Extension that handles button taps on the shield screen.
//

import ManagedSettings
import ManagedSettingsUI
import UIKit

/// Extension that handles user actions on the shield
class ShieldActionExtension: ShieldActionDelegate {

    /// Handle action for a shielded application
    override func handle(
        action: ShieldAction,
        for application: ApplicationToken,
        completionHandler: @escaping (ShieldActionResponse) -> Void
    ) {
        switch action {
        case .primaryButtonPressed:
            handlePrimaryButton(for: application, completionHandler: completionHandler)

        case .secondaryButtonPressed:
            handleSecondaryButton(for: application, completionHandler: completionHandler)

        @unknown default:
            completionHandler(.close)
        }
    }

    /// Handle action for a shielded application in a category
    override func handle(
        action: ShieldAction,
        for application: ApplicationToken,
        in category: ActivityCategory,
        completionHandler: @escaping (ShieldActionResponse) -> Void
    ) {
        // Use same handling as regular application
        handle(action: action, for: application, completionHandler: completionHandler)
    }

    /// Handle action for a shielded web domain
    override func handle(
        action: ShieldAction,
        for webDomain: WebDomain,
        completionHandler: @escaping (ShieldActionResponse) -> Void
    ) {
        switch action {
        case .primaryButtonPressed:
            handlePrimaryButtonForWeb(completionHandler: completionHandler)

        case .secondaryButtonPressed:
            handleSecondaryButtonForWeb(completionHandler: completionHandler)

        @unknown default:
            completionHandler(.close)
        }
    }

    /// Handle action for a shielded web domain in a category
    override func handle(
        action: ShieldAction,
        for webDomain: WebDomain,
        in category: ActivityCategory,
        completionHandler: @escaping (ShieldActionResponse) -> Void
    ) {
        handle(action: action, for: webDomain, completionHandler: completionHandler)
    }

    // MARK: - Primary Button (Choose Alternative)

    private func handlePrimaryButton(
        for application: ApplicationToken,
        completionHandler: @escaping (ShieldActionResponse) -> Void
    ) {
        // Log shield interaction
        logShieldShown(appName: application.localizedDisplayName ?? "Unknown App")

        // Save last blocked app name to App Group
        saveLastBlockedApp(name: application.localizedDisplayName ?? "Unknown App")

        // Open main app to alternatives list
        if let url = URL(string: "tird://choose-alternative") {
            UIApplication.shared.open(url) { success in
                if success {
                    // Defer means keep the shield up while opening the app
                    completionHandler(.defer)
                } else {
                    // If failed to open, just close the shield
                    completionHandler(.close)
                }
            }
        } else {
            completionHandler(.close)
        }
    }

    private func handlePrimaryButtonForWeb(
        completionHandler: @escaping (ShieldActionResponse) -> Void
    ) {
        // Open main app
        if let url = URL(string: "tird://choose-alternative") {
            UIApplication.shared.open(url) { success in
                completionHandler(success ? .defer : .close)
            }
        } else {
            completionHandler(.close)
        }
    }

    // MARK: - Secondary Button (Continue Anyway)

    private func handleSecondaryButton(
        for application: ApplicationToken,
        completionHandler: @escaping (ShieldActionResponse) -> Void
    ) {
        // Log bypass
        logBypass(appName: application.localizedDisplayName ?? "Unknown App")

        // Close the shield and allow access
        completionHandler(.close)
    }

    private func handleSecondaryButtonForWeb(
        completionHandler: @escaping (ShieldActionResponse) -> Void
    ) {
        // Log bypass for web
        logBypass(appName: "Web Domain")

        // Close the shield
        completionHandler(.close)
    }

    // MARK: - App Group Communication

    private func saveLastBlockedApp(name: String) {
        let defaults = UserDefaults(suiteName: "group.com.tird.app")
        defaults?.set(name, forKey: "shared.app.lastBlocked")
    }

    private func logShieldShown(appName: String) {
        // Store shield interaction in App Group for main app to log
        let defaults = UserDefaults(suiteName: "group.com.tird.app")
        let key = "shared.log.shieldShown.\(Date().timeIntervalSince1970)"
        defaults?.set(appName, forKey: key)
    }

    private func logBypass(appName: String) {
        // Store bypass in App Group for main app to log
        let defaults = UserDefaults(suiteName: "group.com.tird.app")
        let key = "shared.log.bypass.\(Date().timeIntervalSince1970)"
        defaults?.set(appName, forKey: key)
    }
}
