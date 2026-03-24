# TIRD - Things I'd Rather Do

An iOS app that helps you regain control over your attention by intercepting distracting apps and presenting alternative activities.

## Philosophy

**You control your devices. Your devices should not control you.**

TIRD isn't about eliminating procrastination—it's about upgrading it. When you don't want to do a hard task right now, you can choose a better alternative instead of defaulting to doom scrolling.

## Features

- 🛡️ Block distracting apps using iOS Screen Time API
- 📝 Create a personalized list of alternative activities
- 🔔 Get reminded of your alternatives when blocked apps are opened
- 📊 Track your choices over time
- 🎯 Simple, focused MVP design

## Requirements

- iOS 17.0+
- Xcode 15.0+
- Apple Developer Account (Individual or Team)
- Family Controls entitlement approval from Apple

## Project Setup

### Step 1: Create Xcode Project

1. Open Xcode
2. Create a new project: **File → New → Project**
3. Select **iOS → App**
4. Configure project:
   - Product Name: `TIRD`
   - Team: Select your team
   - Organization Identifier: `com.yourteam.tird` (or your preferred identifier)
   - Interface: **SwiftUI**
   - Language: **Swift**
   - Storage: **SwiftData** (optional, we're using custom setup)
   - Minimum iOS: **17.0**

### Step 2: Add Extension Targets

You need to add **3 App Extension targets**:

#### 2.1 Shield Configuration Extension

1. **File → New → Target**
2. Select **iOS → App Extension → Screen Time Shield Configuration Extension**
3. Name: `TIRDShieldConfiguration`
4. Bundle Identifier: `com.yourteam.tird.ShieldConfiguration`

#### 2.2 Shield Action Extension

1. **File → New → Target**
2. Select **iOS → App Extension → Screen Time Shield Action Extension**
3. Name: `TIRDShieldAction`
4. Bundle Identifier: `com.yourteam.tird.ShieldAction`

#### 2.3 Device Activity Monitor Extension

1. **File → New → Target**
2. Select **iOS → App Extension → Device Activity Monitor Extension**
3. Name: `TIRDDeviceActivityMonitor`
4. Bundle Identifier: `com.yourteam.tird.DeviceActivityMonitor`

### Step 3: Add Files to Targets

Now add all the Swift files from this repository to their respective targets in Xcode:

#### Main App Target (TIRD)

Add these files to the main app target:
- `TIRD/TIRDApp.swift`
- All files in `TIRD/Domain/`
- All files in `TIRD/Data/`
- All files in `TIRD/Presentation/`

**Important**: Select only the **TIRD** target when adding these files (uncheck extension targets).

#### Extension Targets

For each extension, add only its specific files:

**TIRDShieldConfiguration:**
- `TIRDShieldConfiguration/ShieldConfigurationExtension.swift`
- `TIRDShieldConfiguration/Info.plist` (replace existing)
- `TIRDShieldConfiguration/TIRDShieldConfiguration.entitlements`

**TIRDShieldAction:**
- `TIRDShieldAction/ShieldActionExtension.swift`
- `TIRDShieldAction/Info.plist` (replace existing)
- `TIRDShieldAction/TIRDShieldAction.entitlements`

**TIRDDeviceActivityMonitor:**
- `TIRDDeviceActivityMonitor/DeviceActivityMonitorExtension.swift`
- `TIRDDeviceActivityMonitor/Info.plist` (replace existing)
- `TIRDDeviceActivityMonitor/TIRDDeviceActivityMonitor.entitlements`

### Step 4: Configure App Groups

All 4 targets (main app + 3 extensions) need to share data using App Groups.

For **each target** (TIRD, TIRDShieldConfiguration, TIRDShieldAction, TIRDDeviceActivityMonitor):

1. Select the target in Xcode
2. Go to **Signing & Capabilities**
3. Click **+ Capability**
4. Add **App Groups**
5. Click **+** to add a new App Group
6. Enter: `group.com.tird.app` (or use your own identifier matching `ModelContainer+Setup.swift`)
7. Make sure it's checked/enabled

### Step 5: Apply for Family Controls Entitlement

**CRITICAL**: The Screen Time API requires special approval from Apple.

1. Go to [Apple Developer Portal](https://developer.apple.com)
2. Navigate to **Certificates, Identifiers & Profiles**
3. Select **Identifiers** → find your app identifier
4. Click **Edit**
5. Find **Family Controls** capability
6. Click **Configure** and submit the request form
7. Explain your use case: "App to help users manage screen time by showing alternative activities when distracting apps are opened"
8. Wait for approval (typically 1-2 weeks)

### Step 6: Configure Entitlements

For **each target**, add the **Family Controls** capability:

1. Select target
2. Go to **Signing & Capabilities**
3. Click **+ Capability**
4. Add **Family Controls**

The entitlements files in this repository already have the correct configuration.

### Step 7: Update Bundle Identifiers

Make sure your bundle identifiers match across all files:

- Main app: `com.yourteam.tird`
- Extensions should be: `com.yourteam.tird.ExtensionName`

Update the App Group identifier in `ModelContainer+Setup.swift` if you used a different one:

```swift
static let appGroupIdentifier = "group.com.tird.app"  // Change to match yours
```

### Step 8: Update URL Scheme

The URL scheme `tird://` is used for deep linking from extensions. If you want to use a different scheme:

1. Update `Info.plist` → CFBundleURLTypes
2. Update `DeepLink.parse()` in `URLSchemeHandler.swift`
3. Update URLs in `ShieldActionExtension.swift`

## Building and Running

### Development (Without Entitlement)

While waiting for Apple's entitlement approval, you can develop using mock implementations:

1. **Feature Flag**: In `FeatureFlags.swift`, `screenTimeEnabled` defaults to `false` in DEBUG mode
2. This uses `MockManagedSettingsManager` instead of real Screen Time APIs
3. All UI and data persistence will work normally
4. You just won't see actual app blocking until entitlement is approved

### Testing with Entitlement

Once Apple approves your Family Controls entitlement:

1. Set `SCREEN_TIME_ENABLED=1` environment variable in Xcode scheme, OR
2. Build in Release mode (automatically uses real implementation)
3. **MUST test on a physical iPhone** (Screen Time APIs don't work in Simulator)
4. Grant Screen Time permission when prompted
5. Add alternatives and select apps to block
6. Try opening a blocked app → should see the shield screen

## Architecture Overview

### Three-Layer Clean Architecture

```
┌─────────────────────────────────────┐
│     Presentation (SwiftUI Views)    │
├─────────────────────────────────────┤
│     Domain (Models & Repositories)  │
├─────────────────────────────────────┤
│  Data (SwiftData + Screen Time API) │
└─────────────────────────────────────┘
```

### Key Components

**Domain Layer:**
- `Alternative`: Model for alternative activities
- `DistractingApp`: Model for blocked apps
- `ActivityLog`: Model for tracking user choices
- Repository protocols

**Data Layer:**
- `SwiftData` entities and repositories
- `FamilyControlsManager`: Handles authorization
- `ManagedSettingsManager`: Applies shields to apps
- `AppGroupCommunication`: Extension ↔ Main app communication

**Presentation Layer:**
- `OnboardingView`: First-run setup flow
- `AlternativesListView`: Manage alternatives
- `BlockedAppsView`: Manage blocked apps
- `SettingsView`: App settings

**Extensions:**
- `ShieldConfigurationExtension`: Defines shield appearance
- `ShieldActionExtension`: Handles button taps on shield
- `DeviceActivityMonitorExtension`: Optional activity monitoring

## How It Works

### Normal Flow

1. User completes onboarding:
   - Grants Screen Time permission
   - Adds 3+ alternative activities
   - Selects apps to block

2. User tries to open Instagram (blocked app):
   - iOS Screen Time API intercepts the launch
   - Shows shield screen (configured by ShieldConfigurationExtension)
   - Shield displays: "What would you rather do instead?"

3. User has two choices:

   **A) Choose Alternative:**
   - Taps "Choose Alternative" button
   - ShieldActionExtension opens main app via `tird://choose-alternative`
   - User sees list of alternatives
   - Selects one (e.g., "Go for a walk")
   - Choice is logged and times-chosen counter increments

   **B) Continue Anyway:**
   - Taps "Continue Anyway" button
   - ShieldActionExtension logs bypass
   - Shield closes and user accesses app normally

### Data Flow

```
Main App ←→ App Group UserDefaults ←→ Extensions
    ↓              ↓                      ↓
SwiftData    Shared State           Handle Events
```

Extensions can't directly access SwiftData, so we use App Group UserDefaults for communication:
- Main app saves alternatives list to shared UserDefaults
- Extensions read alternatives for display
- Extensions write events (selections, bypasses) to shared UserDefaults
- Main app reads and logs to SwiftData

## Development Workflow

### Running the App

```bash
# Build and run on simulator (mock mode)
# Select TIRD scheme in Xcode and run

# Build and run on physical device (with entitlement)
# 1. Connect iPhone
# 2. Select your device
# 3. Select TIRD scheme
# 4. Run
```

### Testing Features

**Without Entitlement (Simulator):**
- ✅ Complete onboarding flow
- ✅ Add/edit/delete alternatives
- ✅ "Select" apps (FamilyActivityPicker won't show real apps)
- ✅ Test settings toggles
- ✅ Data persistence
- ❌ Actual app blocking

**With Entitlement (Physical Device):**
- ✅ Everything above PLUS
- ✅ Real app selection with FamilyActivityPicker
- ✅ Actual app blocking with shield screen
- ✅ Shield button interactions
- ✅ Deep linking from extensions
- ✅ Complete end-to-end flow

## Troubleshooting

### "FamilyControls not available" Error

- You're trying to use real Screen Time API without entitlement
- Solution: Use mock mode (DEBUG builds) or wait for Apple approval

### Shield Doesn't Appear

1. Check authorization status in Settings
2. Verify Family Controls entitlement is active
3. Ensure blocking is enabled in app Settings
4. Try force-quitting and reopening the blocked app
5. Check that `isBlockingEnabled` is true in UserDefaults

### Extensions Not Loading

1. Make sure all 3 extensions are added to the main app target's **Embedded Content**
2. Check that all extensions have correct bundle identifiers
3. Verify App Groups are configured for all targets
4. Clean build folder (Shift+Cmd+K) and rebuild

### Deep Links Not Working

1. Check URL scheme is registered in Info.plist
2. Verify `tird://` matches the scheme in extensions
3. Test URL scheme: `xcrun simctl openurl booted "tird://choose-alternative"`

### Data Not Persisting

1. Verify SwiftData model container is initialized correctly
2. Check App Groups are configured correctly
3. Look for errors in Xcode console during save operations

## Privacy & Security

TIRD is designed with privacy in mind:

- ✅ **All data stays on device** - Nothing is sent to servers
- ✅ **No analytics or tracking** - We don't know what you do
- ✅ **No ads or monetization** - Free and open source
- ✅ **Transparent code** - Audit everything in this repo
- ✅ **Standard Apple APIs** - Uses official Screen Time framework

### What Data is Stored Locally:

- Alternative activities you create
- Apps you choose to block
- Log of your choices (chose alternative vs bypassed)
- No app usage data beyond interception events

## Contributing

This is an MVP/prototype. Contributions welcome!

Areas for improvement:
- Statistics dashboard
- Pattern learning and smart suggestions
- Time-based blocking schedules
- Categories for alternatives
- Widget support
- Siri Shortcuts integration

## License

MIT License - See LICENSE file

## Support

- Issues: [GitHub Issues](https://github.com/yourusername/tird/issues)
- Discussions: [GitHub Discussions](https://github.com/yourusername/tird/discussions)

## Credits

Created as a tool to help people take control of their attention in an increasingly distracting world.

**Philosophy**: Technology should serve humanity, not the other way around.

---

## Appendix: File Checklist

### Required Files in Xcode Project

#### Main App Target (TIRD)
- [ ] `TIRDApp.swift`
- [ ] `Info.plist`
- [ ] `TIRD.entitlements`
- [ ] All Swift files in `Domain/`, `Data/`, `Presentation/`

#### TIRDShieldConfiguration Extension
- [ ] `ShieldConfigurationExtension.swift`
- [ ] `Info.plist`
- [ ] `TIRDShieldConfiguration.entitlements`

#### TIRDShieldAction Extension
- [ ] `ShieldActionExtension.swift`
- [ ] `Info.plist`
- [ ] `TIRDShieldAction.entitlements`

#### TIRDDeviceActivityMonitor Extension
- [ ] `DeviceActivityMonitorExtension.swift`
- [ ] `Info.plist`
- [ ] `TIRDDeviceActivityMonitor.entitlements`

### Capabilities Required (All Targets)
- [ ] App Groups: `group.com.tird.app`
- [ ] Family Controls

### Developer Portal Checklist
- [ ] App Identifier created
- [ ] Family Controls capability requested and approved
- [ ] App Group created
- [ ] Provisioning profiles generated for all 4 targets

---

**Ready to take back your attention? Let's build!** 🚀
