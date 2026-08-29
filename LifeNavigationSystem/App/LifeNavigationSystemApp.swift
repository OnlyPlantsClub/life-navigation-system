import SwiftUI

/// Entry point for the Life Navigation System iOS application.
///
/// The first version is local and dependency-free. It presents a single
/// mobile-first dashboard built from the placeholder content in
/// `DashboardService`.
@main
struct LifeNavigationSystemApp: App {
    var body: some Scene {
        WindowGroup {
            DashboardView()
        }
    }
}
