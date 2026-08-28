# Privacy and Security

The system may eventually process financial, health, relationship, location,
calendar, and reflective data. Privacy and security are product requirements,
not implementation details.

## Baseline requirements

- Least-privilege access
- Read-only integrations by default
- Explicit consent per source and account
- No direct storage of online-banking credentials
- Encryption in transit and at rest
- Clear data provenance and purpose
- User-visible import, retention, and deletion controls
- Revocable connections
- Audit history for consequential actions
- Separate authorization for scheduling writes, payments, transfers, or trades
- No payment, transfer, or trade capability in the initial product
- No sensitive raw exports or secrets in source control

## Trust boundaries

The product must distinguish:

- Observed or imported facts
- User-provided beliefs and preferences
- System inferences
- Recommendations
- Uncertainty
- Professional financial, tax, legal, medical, or pastoral advice

## Data minimization

Collect information only when it improves an agreed decision or workflow.
Prefer derived summaries where raw data is unnecessary. Define retention and
deletion behaviour before enabling a sensitive integration.

## Safety of automation

Recommendations are lower risk than actions. The system should progress from
manual workflows to read-only integrations before considering controlled
writes. Consequential actions require explicit, contextual approval and a
recoverable audit trail.

