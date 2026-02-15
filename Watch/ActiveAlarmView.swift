import SwiftUI
import WatchKit

struct ActiveAlarmView: View {
    @ObservedObject var workoutManager: WorkoutManager
    @ObservedObject var connectivityManager: WatchConnectivityManager
    
    @State private var isDismissed = false
    @State private var timer: Timer?
    @AppStorage("lastAlarmDate") var lastAlarmDate: Double = 0
    
    var targetHR: Double {
        connectivityManager.settings.targetHeartRate
    }
    
    var body: some View {
        VStack {
            if isDismissed {
                Text("Good Morning!")
                    .font(.title)
                    .foregroundColor(.green)
                Text("Alarm target reached.")
            } else {
                Text("WAKE UP!")
                    .font(.largeTitle)
                    .fontWeight(.heavy)
                    .foregroundColor(.red)
                    .padding()
                
                VStack(spacing: 10) {
                    Text("Current HR")
                        .font(.headline)
                    Text("\(Int(workoutManager.currentHeartRate)) BPM")
                        .font(.system(size: 40, weight: .bold))
                        .foregroundColor(.blue)
                    
                    Text("Target: > \(Int(targetHR)) BPM")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
                
                Button("Emergency Stop") {
                    stopAlarm()
                }
                .padding(.top, 20)
                .foregroundColor(.red)
            }
        }
        .onAppear {
            startAlarm()
        }
        .onChange(of: workoutManager.currentHeartRate) { newHR in
            if newHR >= targetHR && !isDismissed {
                stopAlarm()
            }
        }
    }
    
    func startAlarm() {
        workoutManager.startWorkout()
        // Provide haptic feedback loop
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            if !isDismissed {
                WKInterfaceDevice.current().play(.failure) // Strong haptic
            }
        }
    }
    
    func stopAlarm() {
        isDismissed = true
        workoutManager.stopWorkout()
        timer?.invalidate()
        timer = nil
        lastAlarmDate = Date().timeIntervalSince1970
    }
}
