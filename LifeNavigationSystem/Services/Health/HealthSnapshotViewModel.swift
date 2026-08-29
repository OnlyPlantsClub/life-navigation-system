import Foundation
import Observation

/// Drives the Physical Health card through the truthful availability/no-data
/// states. It never consults `authorizationStatus(for:)`, because that reports
/// save/share authorization — not read access — and denied read access is
/// indistinguishable from empty data at query time.
@MainActor
@Observable
final class HealthSnapshotViewModel {
    private let provider: HealthProviding
    private var flagStore: HealthAuthorizationFlagStoring

    private(set) var state: HealthSnapshotState

    init(
        provider: HealthProviding,
        flagStore: HealthAuthorizationFlagStoring
    ) {
        self.provider = provider
        self.flagStore = flagStore
        self.state = provider.isAvailable ? .notRequested : .unavailable
    }

    /// Called from the view's `.task`. Never triggers a permission sheet.
    func start() async {
        guard provider.isAvailable else {
            state = .unavailable
            return
        }
        if flagStore.hasRequestedAuthorization {
            // Already asked: auto-fetch without re-requesting (no surprise sheet).
            await fetchSnapshot()
        } else {
            state = .notRequested
        }
    }

    /// First-time tap on "Connect Apple Health". Only this path triggers the
    /// system authorization sheet, and only as a response to the user's tap.
    func connect() async {
        guard case .notRequested = state else { return }
        state = .loading
        do {
            try await provider.requestAuthorization()
            // Records only that the interaction completed — never that read
            // access was granted.
            flagStore.hasRequestedAuthorization = true
            await fetchSnapshot()
        } catch {
            state = .error(error.localizedDescription)
        }
    }

    /// Fetch only; never re-requests authorization. Allowed once a snapshot
    /// has been shown (so a user who later grants access in Settings can
    /// re-fetch), but not during initial consent or an in-flight fetch.
    func refresh() async {
        switch state {
        case .available, .noAccessibleData, .error:
            break
        case .unavailable, .notRequested, .loading:
            return
        }
        await fetchSnapshot()
    }

    private func fetchSnapshot() async {
        state = .loading
        do {
            let snapshot = try await provider.fetchTodaySnapshot()
            state = snapshot.hasAnyMetric ? .available(snapshot) : .noAccessibleData
        } catch {
            state = .error(error.localizedDescription)
        }
    }
}
