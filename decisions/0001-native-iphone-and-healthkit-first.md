# 0001 — Native iPhone first, with Apple Health as the first integration

## Context

The product was previously framed as "Notion-first" with the application stack
still undecided. Discovery was happening in a Notion prototype while this
repository served as the durable specification home.

We need to move from specification to a working, validated application without
building a large data model or asking the user to hand-enter data before the
model is proven useful. The Physical Health dashboard card is the first place a
read-only, automatically populated signal can demonstrate the native
architecture end to end.

## Decision

- Native iPhone is the approved product direction. A SwiftUI iOS application
  (this repository, `LifeNavigationSystem`) is the product, not a prototype.
- Notion is demoted to a discovery scratchpad. It is no longer the product
  surface or the source of truth for product data. This supersedes the earlier
  "Notion-first / stack undecided" framing.
- Automation-first: read-only integrations are preferred because they minimize
  manual entry. Manual forms and manual data-entry surfaces are deliberately
  deferred until an integration proves it cannot supply a signal automatically.
- Apple Health is the first integration. It was chosen to validate the native
  architecture and to populate the Physical Health card automatically with
  read-only data already collected by the device.
- HealthKit is isolated behind the `HealthProviding` protocol. Tests and
  SwiftUI previews use a deterministic `FixtureHealthProvider`; fixture data is
  never presented as real measurements and is visibly labeled "Preview data".
- Read-only access is not treated as a reliable permission signal. Apple does
  not let an app distinguish denied read access from "no matching data," and
  `authorizationStatus(for:)` reports save/share authorization, not read
  access. The app therefore uses honest availability and no-data states, plus a
  persisted "requested" flag that records only that the authorization
  interaction completed — never that read access was granted.

## Alternatives considered

- **Keep Notion as the product surface.** Rejected: it cannot host the native
  health snapshot and keeps the stack undecided.
- **Manual health data entry.** Rejected: automation-first means we prefer a
  read-only source over asking the user to transcribe data.
- **Model a "permission denied" state.** Rejected: it would be untruthful,
  because denied read access and empty data are indistinguishable.
- **Infer read access from `authorizationStatus(for:)`.** Rejected: that API
  reports save/share authorization and would produce a false "granted" signal.
- **Present a permission sheet on app launch.** Rejected: consent must be
  contextual — the user taps "Connect Apple Health" before the system sheet
  appears.

## Evidence and assumptions

- HealthKit provides read-only access to steps, active energy, exercise time,
  resting heart rate, and sleep on iPhone.
- The simulator's Health store is normally empty, so the honest "no accessible
  data" path is what a simulator smoke test will actually show.
- Fixture values are fixed and deterministic (steps 7,432; active energy 512
  kcal; exercise 23 min; resting heart rate 58 bpm; sleep 7h20m) so tests and
  previews are reproducible.

## Consequences and trade-offs

- The Physical Health card now shows live, read-only data (or an honest
  unavailable/no-data/error state) instead of a placeholder.
- The other five dashboard cards remain static placeholders for now.
- An App Store release using HealthKit will require an appropriate privacy
  policy. Producing that privacy policy is outside this milestone.
- Read-only access means we can never report "denied" — which is correct, but it
  means an empty card cannot tell the user why data is missing beyond pointing
  them to Health settings.

## Revisit conditions

- When the native architecture is validated by real (Track B) on-device Health
  retrieval, revisit whether additional read-only integrations should follow the
  same `HealthProviding`-style abstraction.
- When a privacy policy is drafted, record that decision separately and update
  any App Store release checklist.
- If a future integration genuinely needs write access, revisit the read-only
  constraint and add the corresponding usage-description key and audit trail.
