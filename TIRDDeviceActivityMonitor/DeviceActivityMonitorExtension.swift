//
//  DeviceActivityMonitorExtension.swift
//  TIRDDeviceActivityMonitor
//
//  Extension that monitors device activity events (optional for MVP).
//

import DeviceActivity
import Foundation

/// Extension that monitors device activity events
class DeviceActivityMonitorExtension: DeviceActivityMonitor {

    /// Called when an activity interval starts
    override func intervalDidStart(for activity: DeviceActivityName) {
        super.intervalDidStart(for: activity)
        // Optional: Log or react to activity interval starting
        log("Activity interval started: \(activity)")
    }

    /// Called when an activity interval ends
    override func intervalDidEnd(for activity: DeviceActivityName) {
        super.intervalDidEnd(for: activity)
        // Optional: Log or react to activity interval ending
        log("Activity interval ended: \(activity)")
    }

    /// Called when an event threshold is reached
    override func eventDidReachThreshold(_ event: DeviceActivityEvent.Name, activity: DeviceActivityName) {
        super.eventDidReachThreshold(event, activity: activity)
        // Optional: React to threshold events
        log("Event threshold reached: \(event) for activity: \(activity)")
    }

    /// Called when an activity interval is interrupted
    override func intervalWillStartWarning(for activity: DeviceActivityName) {
        super.intervalWillStartWarning(for: activity)
        // Optional: Show warning before interval starts
        log("Activity interval warning: \(activity)")
    }

    /// Called when an activity interval is about to end
    override func intervalWillEndWarning(for activity: DeviceActivityName) {
        super.intervalWillEndWarning(for: activity)
        // Optional: Show warning before interval ends
        log("Activity interval ending warning: \(activity)")
    }

    /// Called when an event is about to reach threshold
    override func eventWillReachThresholdWarning(_ event: DeviceActivityEvent.Name, activity: DeviceActivityName) {
        super.eventWillReachThresholdWarning(event, activity: activity)
        // Optional: Show warning before event threshold
        log("Event threshold warning: \(event) for activity: \(activity)")
    }

    // MARK: - Helpers

    private func log(_ message: String) {
        // Log to App Group UserDefaults for main app to read
        let defaults = UserDefaults(suiteName: "group.com.tird.app")
        let key = "shared.log.monitor.\(Date().timeIntervalSince1970)"
        defaults?.set(message, forKey: key)
    }
}
