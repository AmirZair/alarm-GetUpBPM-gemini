import SwiftUI
import HealthKit

struct ContentView: View {
    @StateObject var healthKitManager = HealthKitManager()
    @StateObject var connectivityManager = ConnectivityManager()
    @State private var alarmTime = Date()
    @State private var useRestingHeartRate = true
    @State private var isAlarmEnabled = false
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Alarm Settings")) {
                    DatePicker("Alarm Time", selection: $alarmTime, displayedComponents: .hourAndMinute)
                    Toggle("Enable Alarm", isOn: $isAlarmEnabled)
                }
                
                Section(header: Text("Heart Rate Baseline")) {
                    Toggle("Use Resting Heart Rate", isOn: $useRestingHeartRate)
                    
                    if useRestingHeartRate {
                        if let manualHR = healthKitManager.restingHeartRate {
                            HStack {
                                Text("Resting HR")
                                Spacer()
                                Text("\(Int(manualHR)) BPM")
                            }
                        } else {
                            Text("Fetching Resting HR...")
                        }
                    } else {
                        if let sleepHR = healthKitManager.sleepMedianHeartRate {
                            HStack {
                                Text("Sleep Median HR")
                                Spacer()
                                Text("\(Int(sleepHR)) BPM")
                            }
                        } else {
                            Text("Computing Sleep Median...")
                        }
                    }
                }
                
                Section {
                    Button("Sync to Watch") {
                        syncSettings()
                    }
                }
            }
            .navigationTitle("PulseWake")
            .onAppear {
                healthKitManager.requestAuthorization()
            }
            .onChange(of: isAlarmEnabled) { _ in syncSettings() }
            .onChange(of: alarmTime) { _ in syncSettings() }
            .onChange(of: useRestingHeartRate) { _ in syncSettings() }
        }
    }
    
    func syncSettings() {
        let baseline = useRestingHeartRate ? healthKitManager.restingHeartRate : healthKitManager.sleepMedianHeartRate
        let settings = AlarmSettings(
            alarmTime: alarmTime,
            useRestingHeartRate: useRestingHeartRate,
            baselineHeartRate: baseline,
            isEnabled: isAlarmEnabled
        )
        connectivityManager.sendSettingsToWatch(settings)
        
        if isAlarmEnabled {
            NotificationManager.shared.requestAuthorization()
            NotificationManager.shared.scheduleAlarm(at: alarmTime)
        } else {
            NotificationManager.shared.cancelAllPending()
        }
    }
}
