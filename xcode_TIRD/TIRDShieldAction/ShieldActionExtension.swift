//
//  ShieldActionExtension.swift
//  TIRDShieldAction
//
//  Extension that handles button taps on the shield screen.
//

import Foundation
import ManagedSettings
import ManagedSettingsUI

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
            handlePrimaryButton(completionHandler: completionHandler)

        case .secondaryButtonPressed:
            logBypass(appName: "Unknown App")
            completionHandler(.close)

        @unknown default:
            completionHandler(.close)
        }
    }

    /// Handle action for a shielded web domain
    override func handle(
        action: ShieldAction,
        for webDomain: WebDomainToken,
        completionHandler: @escaping (ShieldActionResponse) -> Void
    ) {
        switch action {
        case .primaryButtonPressed:
            handlePrimaryButton(completionHandler: completionHandler)

        case .secondaryButtonPressed:
            logBypass(appName: "Web Domain")
            completionHandler(.close)

        @unknown default:
            completionHandler(.close)
        }
    }

    /// Handle action for a shielded category
    override func handle(
        action: ShieldAction,
        for category: ActivityCategoryToken,
        completionHandler: @escaping (ShieldActionResponse) -> Void
    ) {
        switch action {
        case .primaryButtonPressed:
            handlePrimaryButton(completionHandler: completionHandler)

        case .secondaryButtonPressed:
            logBypass(appName: "App Category")
            completionHandler(.close)

        @unknown default:
            completionHandler(.close)
        }
    }

    // MARK: - Primary Button (Choose Alternative)

    private func handlePrimaryButton(
        completionHandler: @escaping (ShieldActionResponse) -> Void
    ) {
        logShieldShown(appName: "Unknown App")

        // Signal to main app that user wants to see alternatives.
        // ShieldActionDelegate cannot open URLs directly; the main app
        // reads this flag when it next becomes active.
        let defaults = UserDefaults(suiteName: "group.com.tird.app")
        defaults?.set(true, forKey: "shared.pendingAlternativeRequest")
        defaults?.set(Date().timeIntervalSince1970, forKey: "shared.pendingAlternativeRequestTime")
        defaults?.synchronize()

        completionHandler(.close)
    }

    // MARK: - App Group Communication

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
