import SwiftUI

/// The mobile-first dashboard: the live Physical Health card first, followed by
/// the five static placeholder sections (financial position, current
/// priorities, life balance, primary bottleneck, and recommended next action).
struct DashboardView: View {
    private let sections = DashboardService.sections

    @State private var healthViewModel: HealthSnapshotViewModel

    init(
        healthProvider: HealthProviding = HealthKitProvider(),
        healthFlagStore: HealthAuthorizationFlagStoring = UserDefaultsHealthAuthorizationFlagStore()
    ) {
        _healthViewModel = State(
            initialValue: HealthSnapshotViewModel(
                provider: healthProvider,
                flagStore: healthFlagStore
            )
        )
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    PhysicalHealthCardView(viewModel: healthViewModel)

                    ForEach(sections) { section in
                        SectionCardView(section: section)
                    }
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Life Navigation")
        }
    }
}

#Preview("Fixture data") {
    DashboardView(
        healthProvider: FixtureHealthProvider(),
        healthFlagStore: InMemoryHealthAuthorizationFlagStore(hasRequestedAuthorization: true)
    )
}

#Preview("Unavailable") {
    DashboardView(healthProvider: FixtureHealthProvider(isAvailable: false))
}

#Preview("No accessible data") {
    DashboardView(
        healthProvider: FixtureHealthProvider(
            snapshot: HealthSnapshot(
                source: .fixture,
                steps: nil,
                activeEnergyKilocalories: nil,
                exerciseMinutes: nil,
                restingHeartRateBPM: nil,
                sleepDuration: nil
            )
        ),
        healthFlagStore: InMemoryHealthAuthorizationFlagStore(hasRequestedAuthorization: true)
    )
}
