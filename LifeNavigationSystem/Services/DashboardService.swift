import Foundation

/// Provides the placeholder content for the first dependency-free dashboard.
///
/// Later versions can replace this static provider with the domain model
/// described in `docs/data-model.md` (objectives, projects, commitments,
/// friction points, constraint hypotheses, interventions, and experiments)
/// without changing the views.
enum DashboardService {
    /// The six dashboard sections, in display order.
    static let sections: [DashboardSection] = DashboardSectionKind.allCases.map { kind in
        DashboardSection(kind: kind, summary: placeholderSummary(for: kind))
    }

    /// The section that represents the recommended next action, if present.
    static var recommendedNextAction: DashboardSection? {
        sections.first { $0.kind == .recommendedNextAction }
    }

    private static func placeholderSummary(for kind: DashboardSectionKind) -> String {
        switch kind {
        case .physicalHealth:
            return "Placeholder — sleep, movement, nutrition, and recovery signals will appear here."
        case .financialPosition:
            return "Placeholder — cash-flow baseline, runway, and recurring costs will appear here."
        case .currentPriorities:
            return "Placeholder — one primary objective and up to three active projects."
        case .lifeBalance:
            return "Placeholder — posture across faith, relationships, health, work, and rest."
        case .primaryBottleneck:
            return "Placeholder — the best-supported constraint hypothesis limiting progress."
        case .recommendedNextAction:
            return "Placeholder — the next low-cost, reversible experiment to run."
        }
    }
}
