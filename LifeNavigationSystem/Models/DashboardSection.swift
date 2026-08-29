import Foundation

/// The fixed dashboard sections for the first mobile-first version.
///
/// Declaration order is meaningful: it is the display order and is asserted by
/// tests so that the dashboard always shows the six required placeholders in
/// the agreed sequence.
enum DashboardSectionKind: String, CaseIterable, Identifiable {
    case physicalHealth
    case financialPosition
    case currentPriorities
    case lifeBalance
    case primaryBottleneck
    case recommendedNextAction

    var id: String { rawValue }

    /// The five placeholder (non-Health) sections, in display order. The
    /// Physical Health card is rendered separately from live HealthKit data and
    /// is therefore not part of the static placeholder list.
    static var staticCardKinds: [DashboardSectionKind] {
        [
            .financialPosition,
            .currentPriorities,
            .lifeBalance,
            .primaryBottleneck,
            .recommendedNextAction,
        ]
    }

    /// Human-readable title shown in the dashboard.
    var title: String {
        switch self {
        case .physicalHealth: return "Physical health"
        case .financialPosition: return "Financial position"
        case .currentPriorities: return "Current priorities"
        case .lifeBalance: return "Life balance"
        case .primaryBottleneck: return "Primary bottleneck"
        case .recommendedNextAction: return "Recommended next action"
        }
    }

    /// SF Symbol used as the section icon.
    var symbolName: String {
        switch self {
        case .physicalHealth: return "heart.fill"
        case .financialPosition: return "dollarsign.circle.fill"
        case .currentPriorities: return "flag.fill"
        case .lifeBalance: return "scalemass.fill"
        case .primaryBottleneck: return "exclamationmark.triangle.fill"
        case .recommendedNextAction: return "arrow.right.circle.fill"
        }
    }
}

/// A single dashboard section placeholder.
struct DashboardSection: Identifiable, Equatable {
    let kind: DashboardSectionKind
    let summary: String

    var id: String { kind.id }
    var title: String { kind.title }
    var symbolName: String { kind.symbolName }
}
