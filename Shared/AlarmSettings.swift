import Foundation

struct AlarmSettings: Codable {
    var alarmTime: Date
    var useRestingHeartRate: Bool
    var baselineHeartRate: Double? // The computed or fetched baseline
    var isEnabled: Bool
    var delta: Double = 10.0 // Default delta above baseline
    
    // Helper to get target HR
    var targetHeartRate: Double {
        return (baselineHeartRate ?? 60.0) + delta
    }
    
    static let defaultSettings = AlarmSettings(
        alarmTime: Date(),
        useRestingHeartRate: true,
        baselineHeartRate: nil,
        isEnabled: false
    )
}
