import SwiftUI

/// The mobile-first dashboard: a single scrollable list of the six placeholder
/// sections (physical health, financial position, current priorities, life
/// balance, primary bottleneck, and recommended next action).
struct DashboardView: View {
    private let sections = DashboardService.sections

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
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

#Preview {
    DashboardView()
}
