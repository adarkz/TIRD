# TIRD - Complete Setup Guide

This guide walks you through setting up the TIRD iOS app from scratch.

## Prerequisites

- [ ] macOS with Xcode 15.0+ installed
- [ ] Apple Developer Account (paid, $99/year)
- [ ] Physical iPhone running iOS 17.0+ for testing
- [ ] Basic understanding of iOS development

## Part 1: Apply for Entitlements (Do This First!)

**⚠️ IMPORTANT**: This takes 1-2 weeks, so start here before coding.

### 1.1 Log into Apple Developer Portal

1. Go to [developer.apple.com](https://developer.apple.com)
2. Sign in with your Apple ID
3. Navigate to **Account**

### 1.2 Request Family Controls Entitlement

1. Go to **Certificates, Identifiers & Profiles**
2. Click **Identifiers** in the sidebar
3. Click the **+** button to create a new App ID (or select existing)

**For New App ID:**
- Description: `TIRD`
- Bundle ID: `com.yourteam.tird` (choose your own)
- Capabilities: Check **Family Controls**
- Click **Continue** → **Register**

**For Existing App ID:**
- Select your app identifier
- Click **Edit**
- Find **Family Controls** in the capabilities list
- Check the box next to it

4. Click **Configure** next to Family Controls
5. Fill out the request form:
   - **App Name**: TIRD - Things I'd Rather Do
   - **Use Case**: Helping users manage screen time by showing alternative activities when distracting apps are opened
   - **How it works**: When users try to open apps they've designated as distracting, the app shows a list of alternative activities they'd rather do (like "go for a walk" or "read a book")
6. Submit and wait for email confirmation (1-2 weeks typically)

### 1.3 Create App Group

1. Still in **Identifiers**
2. Click **+** button
3. Select **App Groups** → Continue
4. Description: `TIRD App Group`
5. Identifier: `group.com.tird.app`
6. Click **Register**

## Part 2: Create Xcode Project

### 2.1 Create New Project

1. Open Xcode
2. **File → New → Project**
3. Select **iOS → App**
4. Click **Next**
5. Configure project:
   - **Product Name**: `TIRD`
   - **Team**: Select your Apple Developer team
   - **Organization Identifier**: `com.yourteam` (your reverse domain)
   - **Bundle Identifier**: Will be `com.yourteam.tird`
   - **Interface**: SwiftUI
   - **Language**: Swift
   - **Storage**: None (we'll use SwiftData manually)
   - **Include Tests**: Check if you want
6. Click **Next**
7. Choose save location (the directory where you cloned this repo)
8. Click **Create**

### 2.2 Set Deployment Target

1. Select **TIRD** project in Navigator
2. Select **TIRD** target
3. Go to **General** tab
4. Set **Minimum Deployments** to **iOS 17.0**

## Part 3: Add Extension Targets

You need 3 extensions. Repeat these steps for each:

### 3.1 Shield Configuration Extension

1. **File → New → Target**
2. Select **iOS** tab at top
3. Scroll to **App Extension** section
4. Select **Screen Time Shield Configuration Extension**
5. Click **Next**
6. Configure:
   - **Product Name**: `TIRDShieldConfiguration`
   - **Team**: Same as main app
   - **Language**: Swift
7. Click **Finish**
8. When prompted "Activate scheme?", click **Cancel** (we'll use main app scheme)

### 3.2 Shield Action Extension

1. **File → New → Target**
2. Select **iOS → App Extension → Screen Time Shield Action Extension**
3. Click **Next**
4. Configure:
   - **Product Name**: `TIRDShieldAction`
   - **Team**: Same as main app
   - **Language**: Swift
5. Click **Finish**
6. Click **Cancel** on activate scheme prompt

### 3.3 Device Activity Monitor Extension

1. **File → New → Target**
2. Select **iOS → App Extension → Device Activity Monitor Extension**
3. Click **Next**
4. Configure:
   - **Product Name**: `TIRDDeviceActivityMonitor`
   - **Team**: Same as main app
   - **Language**: Swift
5. Click **Finish**
6. Click **Cancel** on activate scheme prompt

### 3.4 Verify Targets

You should now see 4 targets in your project:
- TIRD (main app)
- TIRDShieldConfiguration
- TIRDShieldAction
- TIRDDeviceActivityMonitor

## Part 4: Add Source Files to Project

### 4.1 Delete Generated Files

For each extension, delete the auto-generated files:
- `TIRDShieldConfiguration/ShieldConfigurationExtension.swift` → Delete
- `TIRDShieldAction/ShieldActionExtension.swift` → Delete
- `TIRDDeviceActivityMonitor/DeviceActivityMonitorExtension.swift` → Delete

Also delete from main app:
- `TIRD/TIRDApp.swift` → Delete
- `TIRD/ContentView.swift` → Delete (if exists)

### 4.2 Add Main App Files

1. In Finder, navigate to your cloned repo's `TIRD/` directory
2. Drag the entire folder structure into Xcode's TIRD group
3. In the dialog:
   - ✅ **Copy items if needed**
   - ✅ **Create groups**
   - ✅ **TIRD target only** (uncheck extension targets)
4. Click **Finish**

### 4.3 Add Extension Files

For each extension:

**TIRDShieldConfiguration:**
1. Drag files from repo's `TIRDShieldConfiguration/` folder
2. Target: Check **only TIRDShieldConfiguration**
3. Files to add:
   - `ShieldConfigurationExtension.swift`
   - Replace `Info.plist`
   - Add `TIRDShieldConfiguration.entitlements`

**TIRDShieldAction:**
1. Drag files from repo's `TIRDShieldAction/` folder
2. Target: Check **only TIRDShieldAction**
3. Files to add:
   - `ShieldActionExtension.swift`
   - Replace `Info.plist`
   - Add `TIRDShieldAction.entitlements`

**TIRDDeviceActivityMonitor:**
1. Drag files from repo's `TIRDDeviceActivityMonitor/` folder
2. Target: Check **only TIRDDeviceActivityMonitor**
3. Files to add:
   - `DeviceActivityMonitorExtension.swift`
   - Replace `Info.plist`
   - Add `TIRDDeviceActivityMonitor.entitlements`

## Part 5: Configure Capabilities

### 5.1 Main App (TIRD Target)

1. Select **TIRD** target
2. Go to **Signing & Capabilities** tab
3. Click **+ Capability**
4. Add **Family Controls**
5. Click **+ Capability** again
6. Add **App Groups**
7. Click **+** under App Groups
8. Enter: `group.com.tird.app`
9. Enable the checkbox

### 5.2 Each Extension (Repeat for all 3)

For **TIRDShieldConfiguration**:
1. Select target
2. **Signing & Capabilities**
3. Add **Family Controls**
4. Add **App Groups**
5. Add `group.com.tird.app` and enable

Repeat for **TIRDShieldAction** and **TIRDDeviceActivityMonitor**.

### 5.3 Set Entitlements Files

For each target, verify the entitlements file path:

1. Select target
2. **Build Settings** tab
3. Search for "entitlements"
4. Set **Code Signing Entitlements** to:
   - TIRD: `TIRD/TIRD.entitlements`
   - TIRDShieldConfiguration: `TIRDShieldConfiguration/TIRDShieldConfiguration.entitlements`
   - TIRDShieldAction: `TIRDShieldAction/TIRDShieldAction.entitlements`
   - TIRDDeviceActivityMonitor: `TIRDDeviceActivityMonitor/TIRDDeviceActivityMonitor.entitlements`

## Part 6: Configure Info.plist

### 6.1 Main App Info.plist

Replace the auto-generated `TIRD/Info.plist` with the one from the repo, OR manually add:

1. Select `Info.plist`
2. Add key: `NSFamilyControlsUsageDescription`
3. Value: `TIRD needs Screen Time permissions to block distracting apps and show you alternatives when you try to open them.`
4. Add key: `CFBundleURLTypes` (Array)
5. Add item 0 (Dictionary):
   - `CFBundleURLName`: `com.tird.app`
   - `CFBundleURLSchemes` (Array):
     - Item 0: `tird`

## Part 7: Verify Bundle Identifiers

Make sure all bundle IDs follow the pattern:

1. **TIRD** target:
   - Bundle ID: `com.yourteam.tird`

2. **TIRDShieldConfiguration** target:
   - Bundle ID: `com.yourteam.tird.ShieldConfiguration`

3. **TIRDShieldAction** target:
   - Bundle ID: `com.yourteam.tird.ShieldAction`

4. **TIRDDeviceActivityMonitor** target:
   - Bundle ID: `com.yourteam.tird.DeviceActivityMonitor`

To check/set:
1. Select target
2. **General** tab
3. Look at **Bundle Identifier** field

## Part 8: Build Settings

### 8.1 Swift Language Version

For all 4 targets:
1. Select target
2. **Build Settings** tab
3. Search for "swift language"
4. Set **Swift Language Version** to **Swift 5**

### 8.2 Enable SwiftData

Already configured in code, no action needed.

## Part 9: First Build

### 9.1 Clean and Build

1. Select **TIRD** scheme (top bar)
2. Select your **iPhone** as destination (must be physical device)
3. **Product → Clean Build Folder** (Shift+Cmd+K)
4. **Product → Build** (Cmd+B)

### 9.2 Fix Build Errors

Common errors and fixes:

**"Cannot find type 'FamilyActivitySelection'"**
- Make sure Family Controls capability is added
- Clean and rebuild

**"No such module 'SwiftData'"**
- Verify deployment target is iOS 17.0+
- Clean derived data: Xcode → Preferences → Locations → Derived Data → Delete

**"Entitlement not allowed"**
- Wait for Apple's entitlement approval
- Or use mock mode (DEBUG builds work without entitlement)

## Part 10: Run and Test

### 10.1 Development Mode (Mock)

While waiting for entitlement approval:

1. Select **TIRD** scheme
2. Select **Simulator** (any iPhone)
3. Click **Run** (Cmd+R)
4. App should launch successfully
5. You can test all UI flows
6. Actual blocking won't work (using mocks)

### 10.2 Production Mode (Real Blocking)

After entitlement approval:

1. Connect your iPhone via USB
2. Unlock iPhone and trust computer
3. Select **TIRD** scheme
4. Select your **iPhone** as destination
5. Click **Run**
6. On first run, iOS will ask for Screen Time permission
7. Grant permission
8. Complete onboarding
9. Try opening a blocked app → should see shield!

## Part 11: Troubleshooting

### Problem: "Entitlement not supported"

**Solution**: Family Controls entitlement not yet approved by Apple. Use DEBUG mode with mocks, or wait for approval.

### Problem: Extensions not loading

**Solution**:
1. Check that extensions are embedded in main app
2. Verify: TIRD target → General → Frameworks, Libraries, and Embedded Content
3. Should see all 3 extensions with "Embed & Sign"

### Problem: Deep links not working

**Solution**:
1. Verify URL scheme in Info.plist
2. Test with: `xcrun simctl openurl booted "tird://choose-alternative"`
3. Check that URL handling is set up in TIRDApp.swift

### Problem: Data not persisting

**Solution**:
1. Verify App Group is configured for all targets
2. Check group identifier matches in ModelContainer+Setup.swift
3. Look for errors in console when saving

### Problem: FamilyActivityPicker shows nothing

**Solution**:
- FamilyActivityPicker only shows real apps on physical devices
- On simulator, it will be empty (expected)
- You can still test the flow with mock data

## Part 12: Distribution (Optional)

### 12.1 TestFlight

1. Archive the app: **Product → Archive**
2. Upload to App Store Connect
3. Add to TestFlight
4. Invite testers

### 12.2 App Store

1. Complete app metadata in App Store Connect
2. Add screenshots
3. Write privacy policy (required for Screen Time)
4. Submit for review
5. Mention Screen Time usage clearly in review notes

## Checklist

### Initial Setup
- [ ] Applied for Family Controls entitlement
- [ ] Created App Group in Developer Portal
- [ ] Created Xcode project
- [ ] Added 3 extension targets
- [ ] Set deployment target to iOS 17.0

### File Setup
- [ ] Added all main app Swift files
- [ ] Added extension Swift files
- [ ] Replaced Info.plist files
- [ ] Added entitlements files

### Configuration
- [ ] Family Controls capability on all 4 targets
- [ ] App Groups capability on all 4 targets
- [ ] App Group identifier matches in all targets
- [ ] Bundle identifiers follow pattern
- [ ] Entitlements files set in Build Settings
- [ ] URL scheme registered in main app Info.plist

### Testing
- [ ] Project builds without errors
- [ ] App runs in simulator (mock mode)
- [ ] App runs on device (with entitlement)
- [ ] Onboarding flow works
- [ ] Can add alternatives
- [ ] Can select apps to block
- [ ] Shield appears when blocked app opened (with entitlement)
- [ ] Deep links work from extensions

## Next Steps

Once everything is working:

1. Customize the app for your needs
2. Add more features (see README for ideas)
3. Submit to App Store (optional)
4. Share with friends!

## Getting Help

- Check README.md for architecture details
- Look at code comments for implementation notes
- Search Apple's documentation for Screen Time API
- Open an issue on GitHub if stuck

**You've got this!** 🚀
