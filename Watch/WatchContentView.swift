import SwiftUI

struct WatchContentView: View {
    @StateObject var workoutManager = WorkoutManager()
    @StateObject var connectivityManager = WatchConnectivityManager()
    
    var body: some View {
        NavigationView {
            VStack {
                Text("PulseWake")
                    .font(.headline)
                
                if connectivityManager.settings.isEnabled {
                    Text("Alarm Set: \(connectivityManager.settings.alarmTime.formatted(date: .omitted, time: .shortened))")
                        .padding()
                } else {
                    Text("No Alarm Set")
                        .padding()
                }
                
                NavigationLink(destination: ActiveAlarmView(workoutManager: workoutManager, connectivityManager: connectivityManager)) {
                    Text("Test Alarm")
                        .foregroundColor(.red)
                }
            }
        }
        .onAppear {
            workoutManager.requestAuthorization()
        }
    }
}
