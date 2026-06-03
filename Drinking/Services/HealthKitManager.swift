import Foundation
import HealthKit

class HealthKitManager {
    static let shared = HealthKitManager()
    
    private let healthStore = HKHealthStore()
    private let waterType = HKObjectType.quantityType(forIdentifier: .dietaryWater)!
    private let caffeineType = HKObjectType.quantityType(forIdentifier: .dietaryCaffeine)!
    
    var isHealthDataAvailable: Bool {
        HKHealthStore.isHealthDataAvailable()
    }
    
    func requestAuthorization(completion: @escaping (Bool) -> Void) {
        guard isHealthDataAvailable else {
            completion(false)
            return
        }
        
        let typesToShare: Set<HKSampleType> = [
            HKObjectType.quantityType(forIdentifier: .dietaryWater)!,
            HKObjectType.quantityType(forIdentifier: .dietaryCaffeine)!
        ]
        
        let typesToRead: Set<HKObjectType> = [
            HKObjectType.quantityType(forIdentifier: .bodyMass)!,
            HKObjectType.characteristicType(forIdentifier: .biologicalSex)!,
            HKObjectType.quantityType(forIdentifier: .activeEnergyBurned)!
        ]
        
        healthStore.requestAuthorization(toShare: typesToShare, read: typesToRead) { success, error in
            DispatchQueue.main.async {
                completion(success)
            }
        }
    }
    
    // MARK: - Write Water Intake
    func saveWaterIntake(amount: Double, date: Date = Date(), completion: @escaping (Bool) -> Void) {
        let waterQuantity = HKQuantity(unit: .literUnit(with: .milli), doubleValue: amount)
        let waterSample = HKQuantitySample(
            type: waterType,
            quantity: waterQuantity,
            start: date,
            end: date
        )
        
        healthStore.save(waterSample) { success, error in
            DispatchQueue.main.async {
                completion(success)
            }
        }
    }
    
    // MARK: - Write Caffeine
    func saveCaffeine(amount: Double, date: Date = Date(), completion: @escaping (Bool) -> Void) {
        let caffeineQuantity = HKQuantity(unit: .gramUnit(with: .milli), doubleValue: amount)
        let caffeineSample = HKQuantitySample(
            type: caffeineType,
            quantity: caffeineQuantity,
            start: date,
            end: date
        )
        
        healthStore.save(caffeineSample) { success, error in
            DispatchQueue.main.async {
                completion(success)
            }
        }
    }
    
    // MARK: - Read Body Mass
    func fetchBodyMass(completion: @escaping (Double?) -> Void) {
        let bodyMassType = HKObjectType.quantityType(forIdentifier: .bodyMass)!
        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)
        let query = HKSampleQuery(
            sampleType: bodyMassType,
            predicate: nil,
            limit: 1,
            sortDescriptors: [sortDescriptor]
        ) { _, samples, _ in
            DispatchQueue.main.async {
                guard let sample = samples?.first as? HKQuantitySample else {
                    completion(nil)
                    return
                }
                let weight = sample.quantity.doubleValue(for: .gramUnit(with: .kilo))
                completion(weight)
            }
        }
        
        healthStore.execute(query)
    }
    
    // MARK: - Read Biological Sex
    func fetchBiologicalSex() -> Gender? {
        do {
            let biologicalSex = try healthStore.biologicalSex()
            switch biologicalSex.biologicalSex {
            case .male: return .male
            case .female: return .female
            default: return .unspecified
            }
        } catch {
            return nil
        }
    }
    
    // MARK: - Read Today's Water
    func fetchTodayWaterIntake(completion: @escaping (Double) -> Void) {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())
        let predicate = HKQuery.predicateForSamples(withStart: startOfDay, end: Date(), options: .strictStartDate)
        
        let query = HKStatisticsQuery(
            quantityType: waterType,
            quantitySamplePredicate: predicate,
            options: .cumulativeSum
        ) { _, result, _ in
            DispatchQueue.main.async {
                let total = result?.sumQuantity()?.doubleValue(for: .literUnit(with: .milli)) ?? 0
                completion(total)
            }
        }
        
        healthStore.execute(query)
    }
    
    // MARK: - Read Active Energy
    func fetchTodayActiveEnergy(completion: @escaping (Double) -> Void) {
        let activeEnergyType = HKObjectType.quantityType(forIdentifier: .activeEnergyBurned)!
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())
        let predicate = HKQuery.predicateForSamples(withStart: startOfDay, end: Date(), options: .strictStartDate)
        
        let query = HKStatisticsQuery(
            quantityType: activeEnergyType,
            quantitySamplePredicate: predicate,
            options: .cumulativeSum
        ) { _, result, _ in
            DispatchQueue.main.async {
                let total = result?.sumQuantity()?.doubleValue(for: .kilocalorie()) ?? 0
                completion(total)
            }
        }
        
        healthStore.execute(query)
    }
}