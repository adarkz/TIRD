//
//  ShieldConfigurationExtension.swift
//  TIRDShieldConfiguration
//
//  Extension that defines the appearance of the shield screen shown when blocked apps are opened.
//

import ManagedSettings
import ManagedSettingsUI
import UIKit

/// Extension that configures the shield displayed over blocked applications
class ShieldConfigurationExtension: ShieldConfigurationDataSource {

    /// Configuration for shielding applications
    override func configuration(shielding application: Application) -> ShieldConfiguration {
        // Create shield configuration with custom branding
        ShieldConfiguration(
            backgroundBlurStyle: .systemMaterial,
            backgroundColor: nil,
            icon: UIImage(systemName: "hand.raised.fill"),
            title: ShieldConfiguration.Label(
                text: "Take a Moment",
                color: .label
            ),
            subtitle: ShieldConfiguration.Label(
                text: "What would you rather do instead?",
                color: .secondaryLabel
            ),
            primaryButtonLabel: ShieldConfiguration.Label(
                text: "Choose Alternative",
                color: .systemBlue
            ),
            primaryButtonBackgroundColor: .systemBlue,
            secondaryButtonLabel: ShieldConfiguration.Label(
                text: "Continue Anyway",
                color: .systemRed
            )
        )
    }

    /// Configuration for shielding application categories
    override func configuration(shielding application: Application, in category: ActivityCategory) -> ShieldConfiguration {
        // Use the same configuration for category-based shielding
        configuration(shielding: application)
    }

    /// Configuration for shielding web domains
    override func configuration(shielding webDomain: WebDomain) -> ShieldConfiguration {
        // Use similar configuration for web domains
        ShieldConfiguration(
            backgroundBlurStyle: .systemMaterial,
            backgroundColor: nil,
            icon: UIImage(systemName: "hand.raised.fill"),
            title: ShieldConfiguration.Label(
                text: "Take a Moment",
                color: .label
            ),
            subtitle: ShieldConfiguration.Label(
                text: "This website is blocked",
                color: .secondaryLabel
            ),
            primaryButtonLabel: ShieldConfiguration.Label(
                text: "Choose Alternative",
                color: .systemBlue
            ),
            primaryButtonBackgroundColor: .systemBlue,
            secondaryButtonLabel: ShieldConfiguration.Label(
                text: "Continue Anyway",
                color: .systemRed
            )
        )
    }

    /// Configuration for shielding web domains in categories
    override func configuration(shielding webDomain: WebDomain, in category: ActivityCategory) -> ShieldConfiguration {
        configuration(shielding: webDomain)
    }
}
