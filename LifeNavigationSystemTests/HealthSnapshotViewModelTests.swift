import XCTest
@testable import LifeNavigationSystem

@MainActor
final class HealthSnapshotViewModelTests: XCTestCase {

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

    func testUnavailableWhenProviderNotAvailable() async {
        let provider = StubHealthProvider(isAvailable: false)
        let flagStore = InMemoryHealthAuthorizationFlagStore()
        let viewModel = HealthSnapshotViewModel(provider: provider, flagStore: flagStore)

        await viewModel.start()

        XCTAssertEqual(viewModel.state, .unavailable)
    }

    func testStartWithoutFlagStaysNotRequestedAndDoesNotRequest() async {
        let provider = StubHealthProvider()
        let flagStore = InMemoryHealthAuthorizationFlagStore()
        let viewModel = HealthSnapshotViewModel(provider: provider, flagStore: flagStore)

        await viewModel.start()

        XCTAssertEqual(viewModel.state, .notRequested)
        XCTAssertEqual(provider.requestAuthorizationCallCount, 0)
        XCTAssertEqual(provider.fetchTodaySnapshotCallCount, 0)
    }

    func testStartWithFlagAutoFetchesWithoutRequestingAuthorization() async {
        let provider = StubHealthProvider(snapshot: .previewFixture)
        let flagStore = InMemoryHealthAuthorizationFlagStore(hasRequestedAuthorization: true)
        let viewModel = HealthSnapshotViewModel(provider: provider, flagStore: flagStore)

        await viewModel.start()

        XCTAssertEqual(viewModel.state, .available(.previewFixture))
        XCTAssertEqual(provider.requestAuthorizationCallCount, 0)
        XCTAssertEqual(provider.fetchTodaySnapshotCallCount, 1)
    }

    func testStartWithFlagAndEmptySnapshotYieldsNoAccessibleData() async {
        let provider = StubHealthProvider(snapshot: emptySnapshot)
        let flagStore = InMemoryHealthAuthorizationFlagStore(hasRequestedAuthorization: true)
        let viewModel = HealthSnapshotViewModel(provider: provider, flagStore: flagStore)

        await viewModel.start()

        XCTAssertEqual(viewModel.state, .noAccessibleData)
        XCTAssertEqual(provider.requestAuthorizationCallCount, 0)
    }

    func testConnectTransitionsThroughLoadingToAvailableAndSetsFlag() async {
        let provider = StubHealthProvider(snapshot: .previewFixture, pauseOnFetch: true)
        let flagStore = InMemoryHealthAuthorizationFlagStore()
        let viewModel = HealthSnapshotViewModel(provider: provider, flagStore: flagStore)

        await viewModel.start()
        XCTAssertEqual(viewModel.state, .notRequested)

        let connectTask = Task { await viewModel.connect() }
        await provider.waitForFetchStart()
        XCTAssertEqual(viewModel.state, .loading)

        await provider.resumeFetch()
        await connectTask.value

        XCTAssertEqual(viewModel.state, .available(.previewFixture))
        XCTAssertTrue(flagStore.hasRequestedAuthorization)
        XCTAssertEqual(provider.requestAuthorizationCallCount, 1)
        XCTAssertEqual(provider.fetchTodaySnapshotCallCount, 1)
    }

    func testConnectWithEmptySnapshotYieldsNoAccessibleData() async {
        let provider = StubHealthProvider(snapshot: emptySnapshot)
        let flagStore = InMemoryHealthAuthorizationFlagStore()
        let viewModel = HealthSnapshotViewModel(provider: provider, flagStore: flagStore)

        await viewModel.start()
        await viewModel.connect()

        XCTAssertEqual(viewModel.state, .noAccessibleData)
        XCTAssertTrue(flagStore.hasRequestedAuthorization)
    }

    func testThrowingProviderYieldsError() async {
        let provider = StubHealthProvider()
        provider.shouldThrowOnFetch = true
        let flagStore = InMemoryHealthAuthorizationFlagStore(hasRequestedAuthorization: true)
        let viewModel = HealthSnapshotViewModel(provider: provider, flagStore: flagStore)

        await viewModel.start()

        guard case .error(let message) = viewModel.state else {
            return XCTFail("Expected .error, got \(viewModel.state)")
        }
        XCTAssertFalse(message.isEmpty)
    }

    func testRefreshDoesNotRequestAuthorization() async {
        let provider = StubHealthProvider(snapshot: .previewFixture)
        let flagStore = InMemoryHealthAuthorizationFlagStore(hasRequestedAuthorization: true)
        let viewModel = HealthSnapshotViewModel(provider: provider, flagStore: flagStore)

        await viewModel.start()
        XCTAssertEqual(viewModel.state, .available(.previewFixture))

        await viewModel.refresh()
        await viewModel.refresh()

        XCTAssertEqual(provider.requestAuthorizationCallCount, 0)
        XCTAssertEqual(provider.fetchTodaySnapshotCallCount, 3)
        XCTAssertEqual(viewModel.state, .available(.previewFixture))
    }
}

// MARK: - Test doubles

private enum StubError: Error {
    case fetchFailed
}

/// A configurable `HealthProviding` stub used to drive the view model through
/// each state without touching HealthKit.
private final class StubHealthProvider: HealthProviding {
    var isAvailable: Bool
    var snapshot: HealthSnapshot
    var shouldThrowOnFetch = false

    private(set) var requestAuthorizationCallCount = 0
    private(set) var fetchTodaySnapshotCallCount = 0

    private let gate: FetchGate?

    init(
        isAvailable: Bool = true,
        snapshot: HealthSnapshot = .previewFixture,
        pauseOnFetch: Bool = false
    ) {
        self.isAvailable = isAvailable
        self.snapshot = snapshot
        self.gate = pauseOnFetch ? FetchGate() : nil
    }

    func requestAuthorization() async throws {
        requestAuthorizationCallCount += 1
    }

    func fetchTodaySnapshot() async throws -> HealthSnapshot {
        fetchTodaySnapshotCallCount += 1
        await gate?.waitForResume()
        if shouldThrowOnFetch {
            throw StubError.fetchFailed
        }
        return snapshot
    }

    func waitForFetchStart() async {
        await gate?.waitUntilStarted()
    }

    func resumeFetch() async {
        await gate?.resume()
    }
}

/// A small actor that lets a test pause a fetch and deterministically observe
/// the `.loading` state before releasing it.
private actor FetchGate {
    private var started = false
    private var resumed = false
    private var startedWaiters: [CheckedContinuation<Void, Never>] = []
    private var resumeWaiters: [CheckedContinuation<Void, Never>] = []

    func markStarted() {
        started = true
        for waiter in startedWaiters { waiter.resume() }
        startedWaiters.removeAll()
    }

    func waitUntilStarted() async {
        if started { return }
        await withCheckedContinuation { startedWaiters.append($0) }
    }

    func waitForResume() async {
        markStarted()
        if resumed { return }
        await withCheckedContinuation { resumeWaiters.append($0) }
    }

    func resume() {
        resumed = true
        for waiter in resumeWaiters { waiter.resume() }
        resumeWaiters.removeAll()
    }
}
