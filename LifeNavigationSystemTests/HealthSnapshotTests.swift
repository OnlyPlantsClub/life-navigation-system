import XCTest
@testable import LifeNavigationSystem

final class HealthSnapshotTests: XCTestCase {

    private var emptySnapshot: HealthSnapshot {
        HealthSnapshot(
            source: .fixture,
            steps: nil,
            activeEnergyKilocalories: nil,
            exerciseMinutes: nil,
            restingHeartRateBPM: nil,
            sleepDuration: nil
        )
    }

    func testHasAnyMetricIsFalseWhenAllMetricsNil() {
        XCTAssertFalse(emptySnapshot.hasAnyMetric)
    }

    func testHasAnyMetricIsTrueWhenOneMetricPresent() {
        for snapshot in singleMetricSnapshots() {
            XCTAssertTrue(snapshot.hasAnyMetric, "\(snapshot) should report at least one metric")
        }
    }

    func testFixtureSnapshotIsDeterministic() {
        XCTAssertEqual(HealthSnapshot.previewFixture, HealthSnapshot.previewFixture)
    }

    func testFixtureSnapshotUsesFixtureSource() {
        XCTAssertEqual(HealthSnapshot.previewFixture.source, .fixture)
    }

    func testHealthKitSourceIsNotTreatedAsFixture() {
        let snapshot = HealthSnapshot(
            source: .healthKit,
            steps: 1_000,
            activeEnergyKilocalories: nil,
            exerciseMinutes: nil,
            restingHeartRateBPM: nil,
            sleepDuration: nil
        )
        XCTAssertEqual(snapshot.source, .healthKit)
        XCTAssertNotEqual(snapshot.source, .fixture)
        XCTAssertTrue(snapshot.hasAnyMetric)
    }

    private func singleMetricSnapshots() -> [HealthSnapshot] {
        [
            HealthSnapshot(
                source: .fixture, steps: 1, activeEnergyKilocalories: nil,
                exerciseMinutes: nil, restingHeartRateBPM: nil, sleepDuration: nil
            ),
            HealthSnapshot(
                source: .fixture, steps: nil, activeEnergyKilocalories: 1,
                exerciseMinutes: nil, restingHeartRateBPM: nil, sleepDuration: nil
            ),
            HealthSnapshot(
                source: .fixture, steps: nil, activeEnergyKilocalories: nil,
                exerciseMinutes: 1, restingHeartRateBPM: nil, sleepDuration: nil
            ),
            HealthSnapshot(
                source: .fixture, steps: nil, activeEnergyKilocalories: nil,
                exerciseMinutes: nil, restingHeartRateBPM: 1, sleepDuration: nil
            ),
            HealthSnapshot(
                source: .fixture, steps: nil, activeEnergyKilocalories: nil,
                exerciseMinutes: nil, restingHeartRateBPM: nil, sleepDuration: 1
            ),
        ]
    }
}
