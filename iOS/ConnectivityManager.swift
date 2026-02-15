import Foundation
import WatchConnectivity
import Combine

class ConnectivityManager: NSObject, WCSessionDelegate, ObservableObject {
    var session: WCSession
    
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
    
    func sessionDidBecomeInactive(_ session: WCSession) {
        // Handle inactivity
    }
    
    func sessionDidDeactivate(_ session: WCSession) {
        // Handle deactivation
        self.session.activate()
    }
    
    func sendSettingsToWatch(_ settings: AlarmSettings) {
        guard session.isReachable else { return }
        do {
            let data = try JSONEncoder().encode(settings)
            session.sendMessageData(data, replyHandler: nil, errorHandler: { error in
                print("Error sending settings: \(error.localizedDescription)")
            })
        } catch {
            print("Error encoding settings: \(error.localizedDescription)")
        }
    }
}
