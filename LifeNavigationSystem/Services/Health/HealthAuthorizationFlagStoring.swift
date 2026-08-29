import Foundation

/// Persists whether the Health authorization interaction has completed.
///
/// This records only that `requestAuthorization()` was previously called and
/// returned successfully — it must never be interpreted as "read access was
/// granted". Apple does not expose read-access grant state, so denied access
/// and empty data remain indistinguishable at query time.
protocol HealthAuthorizationFlagStoring {
    var hasRequestedAuthorization: Bool { get set }
}

/// `UserDefaults`-backed flag store.
///
/// The key documents that the authorization *interaction* completed. It does
/// not, and cannot, claim that read access was granted.
struct UserDefaultsHealthAuthorizationFlagStore: HealthAuthorizationFlagStoring {
    private static let key = "healthAuthorizationWasRequested"

    var hasRequestedAuthorization: Bool {
        get { UserDefaults.standard.bool(forKey: Self.key) }
        set { UserDefaults.standard.set(newValue, forKey: Self.key) }
    }
}

/// Non-persistent, test-only conformer living in the app target so tests can
/// inject it without touching real `UserDefaults` state.
final class InMemoryHealthAuthorizationFlagStore: HealthAuthorizationFlagStoring {
    var hasRequestedAuthorization: Bool

    init(hasRequestedAuthorization: Bool = false) {
        self.hasRequestedAuthorization = hasRequestedAuthorization
    }
}
