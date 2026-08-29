# Life Navigation System

A personal life-navigation system for choosing fewer priorities, finding the
current bottleneck, reducing high-leverage friction, and making measurable
progress without sacrificing balance.

## Product promise

Help Oliver find the next point of leverage, remove the right friction, and
make measurable progress without sacrificing faith, relationships, health,
financial security, or joy.

## Status

Native iPhone is the approved product direction; this repository is the durable
technical home of the SwiftUI iOS app. Notion is demoted to a discovery
scratchpad.

The current milestone lands a read-only Apple Health snapshot behind the
`HealthProviding` protocol, populating the Physical Health card automatically.
See [decision record 0001](decisions/0001-native-iphone-and-healthkit-first.md).

## Core loop

```text
Orient -> diagnose -> choose -> experiment -> measure -> learn -> repeat
```

## Documentation

- [Product vision](docs/product-vision.md)
- [Product principles](docs/principles.md)
- [Conceptual data model](docs/data-model.md)
- [Leverage Engine](docs/leverage-engine.md)
- [Integration strategy](docs/integrations.md)
- [Privacy and security](docs/privacy-and-security.md)
- [Decision records](decisions/README.md)

## Near-term validation

1. Validate the native iPhone architecture with a read-only Apple Health
   snapshot on the Physical Health card (this milestone).
2. Verify real Health retrieval on a physical device (deferred until a signing
   team and device are available).
3. Test explicit capacity limits: one primary objective, up to three active
   projects, three weekly outcomes, and one main daily outcome.
4. Run small experiments against real bottlenecks, starting with work-arrival
   reliability and financial baselining.
5. Record which recommendations help and which create unnecessary burden.

## Repository conventions

- Product decisions belong in `decisions/`.
- Product and domain specifications belong in `docs/`.
- Disposable explorations belong in `prototypes/`.
- No banking credentials, raw financial exports, health records, relationship
  notes, or production secrets belong in Git.

