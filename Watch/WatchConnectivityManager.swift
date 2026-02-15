import Foundation
import WatchConnectivity
import Combine

class WatchConnectivityManager: NSObject, WCSessionDelegate, ObservableObject {
    var session: WCSession
    @Published var settings: AlarmSettings = .defaultSettings
    
    override init() {
        self.session = .default
        super.init()
        if WCSession.isSupported() {
            self.session.delegate = self
            self.session.activate()
        }
    }
    
    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        // Handle activation
    }
    
    func session(_ session: WCSession, didReceiveMessageData messageData: Data) {
        DispatchQueue.main.async {
            do {
                let settings = try JSONDecoder().decode(AlarmSettings.self, from: messageData)
                self.settings = settings
                print("Received settings: \(settings)")
            } catch {
                print("Error decoding settings: \(error.localizedDescription)")
            }
        }
    }
}
