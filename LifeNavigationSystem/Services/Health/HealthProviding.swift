import Foundation

/// Abstraction over the HealthKit read path so tests and SwiftUI previews can
/// use deterministic fixture data while production uses `HealthKitProvider`.
protocol HealthProviding {
    /// Whether Health data is available on this device at all.
    var isAvailable: Bool { get }

    /// Requests read access (always read-only: nothing is written to Health).
    ///
    /// Callers must treat a successful return as "the authorization interaction
    /// completed", not "every requested read type was granted". Denied access
    /// is indistinguishable from empty data and must not be modeled separately.
    func requestAuthorization() async throws

    /// Fetches a snapshot of today's health data.
    func fetchTodaySnapshot() async throws -> HealthSnapshot
}
