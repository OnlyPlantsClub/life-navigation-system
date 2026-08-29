import Foundation

/// A read-only snapshot of a user's Apple Health data for "today".
///
/// Every metric is independently optional: a user may grant read access
/// selectively, so any metric can be `nil` while others are present. A `nil`
/// metric never implies a permission denial — Apple does not let apps
/// distinguish denied read access from "no matching data".
struct HealthSnapshot: Equatable {
    /// Where this snapshot came from. Fixture snapshots exist only for tests
    /// and SwiftUI previews and must never be presented as real measurements.
    enum Source: Equatable {
        case healthKit
        case fixture
    }

    let source: Source
    let steps: Double?
    let activeEnergyKilocalories: Double?
    let exerciseMinutes: Double?
    let restingHeartRateBPM: Double?
    let sleepDuration: TimeInterval?

    /// `true` when at least one of the five metrics is present.
    var hasAnyMetric: Bool {
        steps != nil
            || activeEnergyKilocalories != nil
            || exerciseMinutes != nil
            || restingHeartRateBPM != nil
            || sleepDuration != nil
    }
}

/// The truthful lifecycle states for the Physical Health card.
///
/// Read-only HealthKit access cannot distinguish "denied" from "no data", so
/// there is deliberately no `denied` case: both situations surface as
/// `noAccessibleData`.
enum HealthSnapshotState: Equatable {
    /// HealthKit is not available on this device.
    case unavailable
    /// The user has not yet been asked for Health access; show the contextual
    /// consent button rather than a surprise permission sheet.
    case notRequested
    /// A query is in flight.
    case loading
    /// A snapshot was produced (any subset of metrics may be present).
    case available(HealthSnapshot)
    /// No metrics were returned for the selected period (denied access and
    /// empty data are indistinguishable by design).
    case noAccessibleData
    /// A top-level query/store failure.
    case error(String)
}
