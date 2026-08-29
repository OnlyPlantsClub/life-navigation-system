import SwiftUI
import UIKit

/// The Physical Health card: a read-only Apple Health snapshot.
///
/// Renders one of the truthful states and never a "permission denied" state,
/// because denied read access and empty data are indistinguishable.
struct PhysicalHealthCardView: View {
    let viewModel: HealthSnapshotViewModel

    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            header
            content
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(.secondarySystemGroupedBackground))
        )
        .task { await viewModel.start() }
    }

    // MARK: - Header

    private var header: some View {
        HStack(spacing: 12) {
            Image(systemName: DashboardSectionKind.physicalHealth.symbolName)
                .font(.title3)
                .foregroundStyle(.tint)
                .frame(width: 32, height: 32)
                .accessibilityHidden(true)

            Text(DashboardSectionKind.physicalHealth.title)
                .font(.headline)

            Spacer(minLength: 0)

            if showsRefresh {
                Button {
                    Task { await viewModel.refresh() }
                } label: {
                    Image(systemName: "arrow.clockwise")
                }
                .buttonStyle(.borderless)
                .accessibilityLabel("Refresh health data")
            }
        }
    }

    private var showsRefresh: Bool {
        switch viewModel.state {
        case .available, .noAccessibleData, .error:
            return true
        case .unavailable, .notRequested, .loading:
            return false
        }
    }

    // MARK: - State content

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .unavailable:
            Text("HealthKit unavailable on this device.")
                .font(.subheadline)
                .foregroundStyle(.secondary)

        case .notRequested:
            VStack(alignment: .leading, spacing: 12) {
                Text("Connect Apple Health to show a read-only snapshot of today's activity. You can choose which data to share.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)

                Button {
                    Task { await viewModel.connect() }
                } label: {
                    Text("Connect Apple Health")
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
            }

        case .loading:
            HStack(spacing: 8) {
                ProgressView()
                Text("Loading…")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

        case .available(let snapshot):
            metricsView(snapshot)

        case .noAccessibleData:
            VStack(alignment: .leading, spacing: 12) {
                Text("No accessible health data was found. You can review access in Health settings.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)

                Button {
                    openSettings()
                } label: {
                    Text("Review access in Settings")
                }
                .buttonStyle(.bordered)
            }

        case .error(let message):
            VStack(alignment: .leading, spacing: 4) {
                Text("Couldn't load health data.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text(message)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    // MARK: - Metrics

    @ViewBuilder
    private func metricsView(_ snapshot: HealthSnapshot) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            if snapshot.source == .fixture {
                Label("Preview data", systemImage: "eyeglasses")
                    .font(.caption)
                    .foregroundStyle(.orange)
            }

            metricRow("Steps", value: valueOrDash(snapshot.steps, unit: "steps"))
            metricRow("Active energy", value: valueOrDash(snapshot.activeEnergyKilocalories, unit: "kcal"))
            metricRow("Exercise", value: valueOrDash(snapshot.exerciseMinutes, unit: "min"))
            metricRow("Resting heart rate", value: valueOrDash(snapshot.restingHeartRateBPM, unit: "bpm"))
            metricRow("Sleep", value: formatSleep(snapshot.sleepDuration))
        }
    }

    private func metricRow(_ label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Spacer(minLength: 8)
            Text(value)
                .font(.subheadline)
                .monospacedDigit()
        }
    }

    private func valueOrDash(_ value: Double?, unit: String) -> String {
        guard let value else { return "—" }
        return "\(value.formatted(.number.precision(.fractionLength(0)))) \(unit)"
    }

    private func formatSleep(_ duration: TimeInterval?) -> String {
        guard let duration else { return "—" }
        let totalMinutes = Int(duration / 60)
        let hours = totalMinutes / 60
        let minutes = totalMinutes % 60
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        }
        return "\(minutes)m"
    }

    private func openSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        openURL(url)
    }
}

#Preview {
    ScrollView {
        VStack(spacing: 12) {
            PhysicalHealthCardView(
                viewModel: HealthSnapshotViewModel(
                    provider: FixtureHealthProvider(),
                    flagStore: InMemoryHealthAuthorizationFlagStore()
                )
            )
        }
        .padding()
    }
    .background(Color(.systemGroupedBackground))
}
