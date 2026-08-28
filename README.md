# Life Navigation System

A personal life-navigation system for choosing fewer priorities, finding the
current bottleneck, reducing high-leverage friction, and making measurable
progress without sacrificing balance.

## Product promise

Help Oliver find the next point of leverage, remove the right friction, and
make measurable progress without sacrificing faith, relationships, health,
financial security, or joy.

## Status

Early product discovery. Notion is the current planning prototype; this
repository is the durable technical and product-specification home.

The immediate goal is to validate the model through real use before selecting
an application stack or building sensitive integrations.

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

1. Use Notion to capture objectives, projects, experiments, friction points,
   and reviews.
2. Test explicit capacity limits: one primary objective, up to three active
   projects, three weekly outcomes, and one main daily outcome.
3. Run small experiments against real bottlenecks, starting with work-arrival
   reliability and financial baselining.
4. Record which recommendations help and which create unnecessary burden.
5. Design software only after useful recurring workflows become clear.

## Repository conventions

- Product decisions belong in `decisions/`.
- Product and domain specifications belong in `docs/`.
- Disposable explorations belong in `prototypes/`.
- No banking credentials, raw financial exports, health records, relationship
  notes, or production secrets belong in Git.

