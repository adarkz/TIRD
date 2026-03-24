# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

**TIRD (Things I'd Rather Do)** is an iOS 17+ app that uses the Screen Time API to intercept distracting apps and show the user a list of alternative activities. It uses SwiftUI, SwiftData, and three App Extensions.

## Build & Run

This is an Xcode project — there is no standalone CLI build. Use Xcode or `xcodebuild`:

```bash
# Build main app (simulator)
xcodebuild -scheme TIRD -destination 'platform=iOS Simulator,name=iPhone 15' build

# Build all targets
xcodebuild -scheme TIRD -destination 'platform=iOS Simulator,name=iPhone 15' build-for-testing

# Test URL scheme on simulator
xcrun simctl openurl booted "tird://choose-alternative"

# Run specific deep link
xcrun simctl openurl booted "tird://alternative-selected?id=<UUID>"
```

In DEBUG mode the app uses mock Screen Time implementations automatically (no entitlement required). To force real Screen Time in DEBUG: set environment variable `SCREEN_TIME_ENABLED=1` in the Xcode scheme.

## Architecture

Three-layer clean architecture:

```
Presentation (SwiftUI Views + @MainActor ViewModels)
    ↓ inject via initializer
Domain (protocol repositories + pure Swift models)
    ↓ implement
Data (SwiftData entities + Screen Time API managers)
```

### Key Patterns

**Real vs Mock via Factory + Feature Flag**
`FeatureFlags.screenTimeEnabled` (in `Data/ScreenTime/FeatureFlags.swift`) controls which implementation is used. `ManagedSettingsManagerFactory.create()` returns either `RealManagedSettingsManager` or `MockManagedSettingsManager`. The same pattern is used for `FamilyControlsManager`.

**Repository Protocol → SwiftData Implementation**
Each domain repository protocol (e.g., `AlternativeRepository`) has a corresponding `SwiftData*Repository` implementation. ViewModels receive protocol types via constructor injection, never concrete types.

**App Group as shared store**
SwiftData itself is stored in the App Group container (`group.com.tird.app`) so it persists across the app and extensions — but extensions cannot query SwiftData. Instead, `AppGroupCommunication` (in `Data/ScreenTime/AppGroupCommunication.swift`) serializes simplified data to `UserDefaults(suiteName:)`. Constants:
- App Group ID: `ModelContainer.appGroupIdentifier` = `"group.com.tird.app"`
- App Group keys: `AppGroupKeys` enum in `AppGroupCommunication.swift`
- UserDefaults keys (onboarding, blocking state): `UserDefaultsKeys` enum in `ModelContainer+Setup.swift`

**ApplicationToken serialization**
Blocked apps store their `ApplicationToken` as `Data` (JSON-encoded) in `DistractingAppEntity.applicationTokenData`. Decode with `JSONDecoder().decode(ApplicationToken.self, from:)` before calling `ManagedSettingsStore`.

**Deep links**
All supported URL schemes are defined in the `DeepLink` enum (`Data/ScreenTime/URLSchemeHandler.swift`):
- `tird://choose-alternative` — open alternatives selection sheet
- `tird://alternative-selected?id=<UUID>` — record a specific alternative
- `tird://settings`, `tird://blocked-apps`

## Project Structure

```
TIRD/                        # Main app target
├── TIRDApp.swift            # Entry point; initializes ModelContainer, handles deep links
├── Domain/
│   ├── Models/              # Pure Swift structs: Alternative, DistractingApp, ActivityLog
│   └── Repositories/        # Protocol definitions (AlternativeRepository, etc.)
├── Data/
│   ├── SwiftData/           # Entities + repository implementations + ModelContainer+Setup.swift
│   └── ScreenTime/          # FamilyControlsManager, ManagedSettingsManager (real+mock),
│                            #   AppGroupCommunication, URLSchemeHandler, FeatureFlags
└── Presentation/
    ├── Onboarding/          # Multi-step flow (Welcome→Permissions→Alternatives→Apps→Complete)
    ├── Alternatives/        # AlternativesListView + AlternativesViewModel
    ├── BlockedApps/         # BlockedAppsView + BlockedAppsViewModel
    ├── Settings/            # SettingsView + SettingsViewModel
    └── MainTabView.swift

TIRDShieldConfiguration/    # Extension: shield UI appearance
TIRDShieldAction/           # Extension: handles primary/secondary button taps → opens tird://
TIRDDeviceActivityMonitor/  # Extension: optional activity monitoring (minimal MVP use)
```

## Extension Communication Flow

Extensions run in separate processes and cannot import main app code. The shield flow:

1. User opens a blocked app → iOS shows shield (configured by `TIRDShieldConfiguration`)
2. User taps "Choose Alternative" → `TIRDShieldAction` saves app name to App Group UserDefaults, opens `tird://choose-alternative`, returns `.defer`
3. Main app receives URL → `DeepLinkHandler` sets `activeDeepLink = .chooseAlternative`
4. `TIRDApp` shows `AlternativeSelectionSheet` as overlay
5. User selects alternative → `AlternativesViewModel.selectAlternative()` increments counter, logs to SwiftData, writes to App Group

## Critical Xcode Configuration

All 4 targets (TIRD + 3 extensions) require:
- **App Groups** capability with `group.com.tird.app`
- **Family Controls** capability

If you change the App Group identifier, update it in `ModelContainer+Setup.swift` AND all 4 entitlements files AND Xcode capabilities for all 4 targets.

Bundle ID pattern: `com.<team>.tird`, `com.<team>.tird.ShieldConfiguration`, etc.

## SwiftData Previews & Testing

Use `ModelContainer.createPreviewContainer()` (in-memory, pre-populated with sample data) for SwiftUI previews and unit tests. The production container uses `ModelContainer.createSharedContainer()` which stores in the App Group.
