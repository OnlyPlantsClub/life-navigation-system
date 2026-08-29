import Foundation
import HealthKit
import os

/// Production HealthKit read provider.
///
/// Access is read-only: nothing is ever written to Health. Each metric is
/// fetched independently so a user who grants access selectively still gets a
/// partial, truthful snapshot.
struct HealthKitProvider: HealthProviding {
    private let store = HKHealthStore()
    private static let logger = Logger(
        subsystem: "com.onlyplantsclub.LifeNavigationSystem",
        category: "HealthKit"
    )

    /// The read types this milestone exposes. `toShare` is always empty.
    static let readTypes: Set<HKObjectType> = {
        var types: Set<HKObjectType> = []
        if let steps = HKObjectType.quantityType(forIdentifier: .stepCount) {
            types.insert(steps)
        }
        if let energy = HKObjectType.quantityType(forIdentifier: .activeEnergyBurned) {
            types.insert(energy)
        }
        if let exercise = HKObjectType.quantityType(forIdentifier: .appleExerciseTime) {
            types.insert(exercise)
        }
        if let restingHR = HKObjectType.quantityType(forIdentifier: .restingHeartRate) {
            types.insert(restingHR)
        }
        if let sleep = HKObjectType.categoryType(forIdentifier: .sleepAnalysis) {
            types.insert(sleep)
        }
        return types
    }()

    var isAvailable: Bool {
        HKHealthStore.isHealthDataAvailable()
    }

    func requestAuthorization() async throws {
        // Read-only: the share set is always empty. Do not add a write
        // usage-description key — nothing is written to Health.
        try await store.requestAuthorization(toShare: [], read: Self.readTypes)
    }

    func fetchTodaySnapshot() async throws -> HealthSnapshot {
        // Top-level store failure: surface as an error, not as "no data".
        guard HKHealthStore.isHealthDataAvailable() else {
            throw HealthKitProviderError.storeUnavailable
        }

        let now = Date()
        let startOfDay = Calendar.current.startOfDay(for: now)

        // Each metric is fetched independently and is independently optional:
        // a per-metric failure becomes `nil` for that metric only (and is
        // logged), never a failure of the whole snapshot.
        async let steps = optionalized("steps") {
            try await self.cumulativeSum(
                .stepCount, unit: .count(), from: startOfDay, to: now
            )
        }
        async let energy = optionalized("active energy") {
            try await self.cumulativeSum(
                .activeEnergyBurned, unit: .kilocalorie(), from: startOfDay, to: now
            )
        }
        async let exercise = optionalized("exercise minutes") {
            try await self.cumulativeSum(
                .appleExerciseTime, unit: .minute(), from: startOfDay, to: now
            )
        }
        async let restingHR = optionalized("resting heart rate") {
            try await self.mostRecentQuantity(
                .restingHeartRate,
                unit: HKUnit.count().unitDivided(by: .minute()),
                from: startOfDay,
                to: now
            )
        }
        async let sleep = optionalized("sleep") {
            try await self.mostRecentNightSleep(now: now)
        }

        return await HealthSnapshot(
            source: .healthKit,
            steps: steps,
            activeEnergyKilocalories: energy,
            exerciseMinutes: exercise,
            restingHeartRateBPM: restingHR,
            sleepDuration: sleep
        )
    }

    // MARK: - Metric queries

    /// Cumulative sum of a quantity type over the given interval, or `nil` when
    /// the type is unavailable or no samples exist.
    private func cumulativeSum(
        _ identifier: HKQuantityTypeIdentifier,
        unit: HKUnit,
        from start: Date,
        to end: Date
    ) async throws -> Double? {
        guard let quantityType = HKQuantityType.quantityType(forIdentifier: identifier) else {
            return nil
        }
        let predicate = HKQuery.predicateForSamples(
            withStart: start, end: end, options: .strictStartDate
        )
        let statistics = try await statisticsQuery(
            quantityType: quantityType,
            predicate: predicate,
            options: .cumulativeSum
        )
        return statistics?.sumQuantity()?.doubleValue(for: unit)
    }

    /// Most recent quantity sample in the interval (used for resting heart rate).
    private func mostRecentQuantity(
        _ identifier: HKQuantityTypeIdentifier,
        unit: HKUnit,
        from start: Date,
        to end: Date
    ) async throws -> Double? {
        guard let quantityType = HKQuantityType.quantityType(forIdentifier: identifier) else {
            return nil
        }
        let predicate = HKQuery.predicateForSamples(
            withStart: start, end: end, options: .strictStartDate
        )
        let sort = [NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)]
        let samples = try await sampleQuery(
            type: quantityType, predicate: predicate, sortDescriptors: sort, limit: 1
        )
        guard let quantitySample = samples.first as? HKQuantitySample else { return nil }
        return quantitySample.quantity.doubleValue(for: unit)
    }

    /// Total "asleep" duration for the most recent night, falling back to
    /// ".inBed" when no asleep samples are present; `nil` when there are none.
    private func mostRecentNightSleep(now: Date) async throws -> TimeInterval? {
        guard let sleepType = HKObjectType.categoryType(forIdentifier: .sleepAnalysis) else {
            return nil
        }
        let calendar = Calendar.current
        let start = calendar.date(byAdding: .day, value: -2, to: now) ?? now
        let predicate = HKQuery.predicateForSamples(
            withStart: start, end: now, options: .strictStartDate
        )
        let sort = [NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)]
        let samples = try await sampleQuery(
            type: sleepType, predicate: predicate, sortDescriptors: sort, limit: 0
        )

        let entries: [(start: Date, end: Date, value: HKCategoryValueSleepAnalysis)] =
            samples.compactMap { sample in
                guard let category = sample as? HKCategorySample,
                      let value = HKCategoryValueSleepAnalysis(rawValue: category.value),
                      value == .inBed || Self.isAsleep(value) else {
                    return nil
                }
                return (category.startDate, category.endDate, value)
            }

        // Anchor the "night" at the most recent sleep-related sample's end time.
        guard let latest = entries.max(by: { $0.end < $1.end }) else { return nil }
        let nightEnd = latest.end
        let nightStart = calendar.date(byAdding: .hour, value: -12, to: nightEnd) ?? nightEnd

        func overlaps(_ entry: (start: Date, end: Date, value: HKCategoryValueSleepAnalysis)) -> Bool {
            entry.start <= nightEnd && entry.end >= nightStart
        }

        let asleep = entries.filter { Self.isAsleep($0.value) && overlaps($0) }
        let inBed = entries.filter { $0.value == .inBed && overlaps($0) }

        func total(_ items: [(start: Date, end: Date, value: HKCategoryValueSleepAnalysis)]) -> TimeInterval {
            items.reduce(0) { $0 + $1.end.timeIntervalSince($1.start) }
        }

        let asleepDuration = total(asleep)
        if asleepDuration > 0 { return asleepDuration }

        let inBedDuration = total(inBed)
        return inBedDuration > 0 ? inBedDuration : nil
    }

    private static func isAsleep(_ value: HKCategoryValueSleepAnalysis) -> Bool {
        switch value {
        case .asleepUnspecified, .asleepCore, .asleepDeep, .asleepREM:
            return true
        default:
            return false
        }
    }

    // MARK: - Async query wrappers

    private func statisticsQuery(
        quantityType: HKQuantityType,
        predicate: NSPredicate,
        options: HKStatisticsOptions
    ) async throws -> HKStatistics? {
        try await withCheckedThrowingContinuation { continuation in
            let query = HKStatisticsQuery(
                quantityType: quantityType,
                quantitySamplePredicate: predicate,
                options: options
            ) { _, statistics, error in
                if let error {
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume(returning: statistics)
                }
            }
            store.execute(query)
        }
    }

    private func sampleQuery(
        type: HKSampleType,
        predicate: NSPredicate,
        sortDescriptors: [NSSortDescriptor],
        limit: Int
    ) async throws -> [HKSample] {
        try await withCheckedThrowingContinuation { continuation in
            let query = HKSampleQuery(
                sampleType: type,
                predicate: predicate,
                limit: limit,
                sortDescriptors: sortDescriptors
            ) { _, samples, error in
                if let error {
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume(returning: samples ?? [])
                }
            }
            store.execute(query)
        }
    }

    // MARK: - Per-metric error isolation

    private func optionalized<T>(
        _ label: String,
        _ operation: () async throws -> T?
    ) async -> T? {
        do {
            return try await operation()
        } catch {
            Self.logger.error("HealthKit metric '\(label, privacy: .public)' failed: \(error.localizedDescription, privacy: .public)")
            return nil
        }
    }
}

enum HealthKitProviderError: LocalizedError {
    case storeUnavailable

    var errorDescription: String? {
        switch self {
        case .storeUnavailable:
            return "HealthKit is unavailable on this device."
        }
    }
}
