import Foundation
import HealthKit

class HeartRateUtils {
    
    /// Computes the median heart rate from a list of samples
    /// - Parameter samples: Array of HKQuantitySample representing heart rate
    /// - Returns: Median heart rate as Double, or nil if empty
    static func computeMedianHeartRate(from samples: [HKQuantitySample]) -> Double? {
        guard !samples.isEmpty else { return nil }
        
        let heartRates = samples.map { $0.quantity.doubleValue(for: HKUnit.count().unitDivided(by: HKUnit.minute())) }
        let sortedRates = heartRates.sorted()
        
        let count = sortedRates.count
        if count % 2 == 0 {
            return (sortedRates[count / 2 - 1] + sortedRates[count / 2]) / 2.0
        } else {
            return sortedRates[count / 2]
        }
    }
}
