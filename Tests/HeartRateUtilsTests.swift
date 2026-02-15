import XCTest
import HealthKit

class HeartRateUtilsTests: XCTestCase {

    func testMedianCalculationOdd() {
        let samples = createSamples(values: [60, 70, 80])
        let median = HeartRateUtils.computeMedianHeartRate(from: samples)
        XCTAssertEqual(median, 70)
    }
    
    func testMedianCalculationEven() {
        let samples = createSamples(values: [60, 70, 80, 90])
        let median = HeartRateUtils.computeMedianHeartRate(from: samples)
        // (70 + 80) / 2 = 75
        XCTAssertEqual(median, 75)
    }
    
    func testMedianCalculationEmpty() {
        let samples = createSamples(values: [])
        let median = HeartRateUtils.computeMedianHeartRate(from: samples)
        XCTAssertNil(median)
    }
    
    // Helper to create mocked HKQuantitySamples
    func createSamples(values: [Double]) -> [HKQuantitySample] {
        let type = HKQuantityType.quantityType(forIdentifier: .heartRate)!
        let unit = HKUnit.count().unitDivided(by: HKUnit.minute())
        let now = Date()
        
        return values.map { val in
            let quantity = HKQuantity(unit: unit, doubleValue: val)
            return HKQuantitySample(type: type, quantity: quantity, start: now, end: now)
        }
    }
}
