import SwiftUI

/// Entry point for the Life Navigation System iOS application.
///
/// Presents the mobile-first dashboard. The Physical Health card is wired to
/// the read-only `HealthKitProvider` by `DashboardView`'s default parameter;
/// the remaining five sections come from `DashboardService`.
@main
struct LifeNavigationSystemApp: App {
    var body: some Scene {
        WindowGroup {
            DashboardView()
        }
    }
}
