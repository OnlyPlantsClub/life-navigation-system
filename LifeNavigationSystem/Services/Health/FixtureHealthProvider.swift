import Foundation

/// Deterministic, non-persistent Health provider for tests and SwiftUI
/// previews. Its snapshots carry `source == .fixture` so the UI can visibly
/// label them "Preview data" and never mistake them for real measurements.
struct FixtureHealthProvider: HealthProviding {
    private let availability: Bool
    private let snapshot: HealthSnapshot

    init(
        isAvailable: Bool = true,
        snapshot: HealthSnapshot = .previewFixture
    ) {
        self.availability = isAvailable
        self.snapshot = snapshot
    }

    var isAvailable: Bool { availability }

    func requestAuthorization() async throws {
        // No-op: there is nothing to authorize against a fixture.
    }

    func fetchTodaySnapshot() async throws -> HealthSnapshot {
        snapshot
    }
}

extension HealthSnapshot {
    /// Fixed plausible fixture values used by previews and tests.
    static let previewFixture = HealthSnapshot(
        source: .fixture,
        steps: 7_432,
        activeEnergyKilocalories: 512,
        exerciseMinutes: 23,
        restingHeartRateBPM: 58,
        sleepDuration: 7 * 3_600 + 20 * 60 // 7h20m
    )
}
