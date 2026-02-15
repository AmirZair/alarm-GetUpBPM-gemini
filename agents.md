# AGENTS.MD - GetUpBPM Project Memory

## Project Overview
**GetUpBPM** is a dual-platform (iOS + watchOS) prototype application designed to wake users up by requiring physical activity. The alarm, running on the Apple Watch, gated by a heart rate threshold. It only silences when the user's live heart rate exceeds a computed baseline (e.g., Resting HR + Delta).

## Technology Stack
- **Language**: Swift
- **UI Framework**: SwiftUI
- **Data/Sensors**: HealthKit (Heart Rate, Sleep Analysis, Workout Sessions)
- **Connectivity**: WatchConnectivity (WCSession) for syncing settings between iOS and Watch.
- **Notifications**: UserNotifications (iOS Local Notifications).
- **Background Execution**: WatchOS "Workout Processing" background mode to keep the app alive and measuring heart rate when the screen is off.

## Codebase Structure
The project is divided into three main modules:

### 1. Shared (`/Shared`)
Contains code common to both iOS and WatchOS targets.
- **`AlarmSettings.swift`**: `Codable` struct defining the data model for alarm configuration (time, enabled state, baseline source).
- **`HeartRateUtils.swift`**: Logic for statistical analysis (e.g., computing median heart rate from sleep samples).

### 2. iOS App (`/iOS`)
Responsible for configuration and scheduling.
- **`ContentView.swift`**: Main UI for setting alarm time and baseline preference.
- **`HealthKitManager.swift`**: Requests HealthKit permissions (Read: HR, Resting HR, Sleep Analysis) and fetches/computes the baseline line.
- **`ConnectivityManager.swift`**: Sends `AlarmSettings` to the Watch app via `WCSession`.
- **`NotificationManager.swift`**: Schedules local notifications on the iPhone as a backup/companion to the watch alarm.

### 3. WatchOS App (`/Watch`)
Responsible for the active alarm loop and sensor monitoring.
- **`WatchContentView.swift`**: Displays current status and allows manual "Test Alarm" execution.
- **`ActiveAlarmView.swift`**: The "Ring" screen. Plays haptics, shows current/target HR, and monitors for the stop condition (`currentHR > targetHR`).
- **`WorkoutManager.swift`**: Manages an `HKWorkoutSession` and `HKLiveWorkoutBuilder`. **CRITICAL**: This session must be active for the app to receive high-frequency heart rate updates in the background.
- **`WatchConnectivityManager.swift`**: Receives settings from the iOS app.

### 4. Tests (`/Tests`)
- **`HeartRateUtilsTests.swift`**: Unit tests ensuring the median calculation logic handles various data sets (odd/even counts, empty sets) correctly.

## Build & Run Instructions

### Prerequisites
- Xcode 14+
- Physical iPhone and Apple Watch are **strongly recommended**.
    - *Reason*: HealthKit data and WatchConnectivity are difficult or impossible to fully simulate in the iOS Simulator.

### Configuration
1. **Targets**: ensure you have two application targets (iOS App and Watch App).
2. **Capabilities**:
    - **iOS**: HealthKit.
    - **Watch**: HealthKit, **Background Modes (Workout Processing)**.
3. **Info.plist**: Both targets must include `NSHealthShareUsageDescription` and `NSHealthUpdateUsageDescription`.

### Deployment
1. Open the project in Xcode.
2. Select the iOS target and run on the paired physical iPhone.
3. Trust the developer certificate on the device if necessary.
4. Select the Watch target and run on the paired physical Watch.

## Testing Implementation

### Unit Tests
Located in `Tests/`. Run via `Cmd+U` in Xcode. Focuses on pure logic (math utils).

### Manual Verification Flow
1. **Launch iOS**: Grant permissions. Enable Alarm. Sync.
2. **Launch Watch**: Grant permissions. Verify "Alarm Set" time matches.
3. **Trigger**:
    - *Real*: Wait for alarm time (requires background implementation connecting Notification -> App Launch, currently prototype relies on manual "Test" or foreground).
    - *Simulated*: Tap "Test Alarm" on Watch.
4. **Dismiss**:
    - The watch will vibrate and show "WAKE UP".
    - Jump/move to raise HR.
    - Once `Current HR > Target`, the screen changes to "Good Morning".

## Future Considerations
- **Background Wake**: The current prototype relies on the user or a notification opening the app to start the `HKWorkoutSession`. For a production alarm, consider using `WKExtendedRuntimeSession` or responding to a local notification action to start the workout immediately.
- **Reliability**: WatchConnectivity `transferUserInfo` is preferable for non-instant settings sync.
