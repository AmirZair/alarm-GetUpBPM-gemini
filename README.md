# PulseWake

PulseWake is a prototype iOS + watchOS application that implements a heart-rate gated alarm system. The alarm continues to ring until the user's heart rate exceeds a computed or manual baseline, ensuring the user is physically awake and active.

## Features

### iOS App
- **Alarm Configuration**: Set alarm time and enable/disable the alarm.
- **Baseline Settings**: Choose between a manual resting heart rate (read from HealthKit) or a computed median sleep heart rate.
- **HealthKit Integration**: Requests necessary permissions to read heart rate and sleep analysis data.
- **Connectivity**: Syncs settings to the Apple Watch app.

### WatchOS App
- **Live Heart Rate Monitoring**: Uses `HKWorkoutSession` to keep the app active and monitoring heart rate even when the screen is off (requires "Workout Processing" background mode).
- **Smart Gating**: Compares live heart rate against the target threshold (Baseline + Delta).
- **Haptic/Visual Alarm**: Triggers strong haptics and a full-screen "WAKE UP" interface.
- **Emergency Stop**: Safety mechanism to stop the alarm manually if needed.

## Project Structure

- `Shared/`: Common data models (`AlarmSettings`) and utilities (`HeartRateUtils`).
- `iOS/`: iOS-specific UI and Managers (`HealthKitManager`, `ConnectivityManager`, `NotificationManager`).
- `Watch/`: WatchOS-specific UI and Managers (`WorkoutManager`, `WatchConnectivityManager`, `AlarmLogic`).
- `Tests/`: Unit tests for shared logic.

## Usage

1. **Permissions**: Grant HealthKit permissions on both iOS and Watch apps upon first launch.
2. **Setup**: On iOS, set an alarm time and enable it. Tap "Sync to Watch".
3. **Execution**: When the alarm time is reached (simulated via "Test Alarm" on Watch for this prototype), the Watch will vibrate and monitor HR.
4. **Dismissal**: Raise your heart rate (e.g., jumping jacks) above the displayed target to silence the alarm.

## Requirements
- Xcode 14+
- iOS 16+
- watchOS 9+
- Physical devices recommended for HealthKit and Connectivity testing.

## Agent
Built by Antigravity.
