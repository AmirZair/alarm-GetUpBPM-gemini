import Foundation
import HealthKit

class HealthKitManager: ObservableObject {
    let healthStore = HKHealthStore()
    
    @Published var restingHeartRate: Double?
    @Published var sleepMedianHeartRate: Double?
    @Published var isAuthorized = false
    
    func requestAuthorization() {
        let typesToRead: Set<HKObjectType> = [
            HKObjectType.quantityType(forIdentifier: .heartRate)!,
            HKObjectType.quantityType(forIdentifier: .restingHeartRate)!,
            HKObjectType.categoryType(forIdentifier: .sleepAnalysis)!
        ]
        
        healthStore.requestAuthorization(toShare: nil, read: typesToRead) { success, error in
            DispatchQueue.main.async {
                self.isAuthorized = success
                if success {
                    self.fetchRestingHeartRate()
                    self.computeSleepMedianHeartRate()
                }
            }
        }
    }
    
    func fetchRestingHeartRate() {
        guard let restingType = HKSampleType.quantityType(forIdentifier: .restingHeartRate) else { return }
        
        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)
        let query = HKSampleQuery(sampleType: restingType, predicate: nil, limit: 1, sortDescriptors: [sortDescriptor]) { _, samples, _ in
            guard let sample = samples?.first as? HKQuantitySample else { return }
            let bpm = sample.quantity.doubleValue(for: HKUnit.count().unitDivided(by: HKUnit.minute()))
            DispatchQueue.main.async {
                self.restingHeartRate = bpm
            }
        }
        healthStore.execute(query)
    }
    
    func computeSleepMedianHeartRate() {
        // 1. Get sleep intervals from the last 7 days
        guard let sleepType = HKObjectType.categoryType(forIdentifier: .sleepAnalysis),
              let heartRateType = HKObjectType.quantityType(forIdentifier: .heartRate) else { return }
        
        let now = Date()
        let startDate = Calendar.current.date(byAdding: .day, value: -7, to: now)!
        let predicate = HKQuery.predicateForSamples(withStart: startDate, end: now, options: .strictStartDate)
        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)
        
        let sleepQuery = HKSampleQuery(sampleType: sleepType, predicate: predicate, limit: HKObjectQueryNoLimit, sortDescriptors: [sortDescriptor]) { _, samples, _ in
            guard let sleepSamples = samples as? [HKCategorySample] else { return }
            
            // Filter for asleep samples
            let asleepSamples = sleepSamples.filter { $0.value == HKCategoryValueSleepAnalysis.asleep.rawValue }
            
            // Construct a predicate for heart rate samples within these sleep intervals
            var heartRatePredicates: [NSPredicate] = []
            for sample in asleepSamples {
                let p = HKQuery.predicateForSamples(withStart: sample.startDate, end: sample.endDate, options: .strictStartDate)
                heartRatePredicates.append(p)
            }
            
            guard !heartRatePredicates.isEmpty else { return }
            let combinedPredicate = NSCompoundPredicate(orPredicateWithSubpredicates: heartRatePredicates)
            
            let hrQuery = HKSampleQuery(sampleType: heartRateType, predicate: combinedPredicate, limit: HKObjectQueryNoLimit, sortDescriptors: [sortDescriptor]) { _, hrSamples, _ in
                guard let quantitySamples = hrSamples as? [HKQuantitySample] else { return }
                
                let median = HeartRateUtils.computeMedianHeartRate(from: quantitySamples)
                DispatchQueue.main.async {
                    self.sleepMedianHeartRate = median
                }
            }
            self.healthStore.execute(hrQuery)
        }
        healthStore.execute(sleepQuery)
    }
}
