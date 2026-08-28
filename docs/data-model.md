# Conceptual Data Model

This is a domain model, not a database schema. It should be tested in Notion
before being translated into application tables or APIs.

## Core entities

### Life area

A durable domain of life such as faith, relationships, finances, work, health,
or creativity.

Key attributes: name, seasonal posture, desired condition, protected minimum,
review cadence.

### Objective

An outcome that matters during the current season.

Key attributes: statement, rationale, success measure, target horizon, status,
related life areas, priority, assumptions.

### Project

A finite body of work that advances an objective.

Key attributes: outcome, state, objective, estimated effort, next action,
dependencies, active-from and review dates.

### Commitment

An obligation consuming time, money, attention, or another resource.

States: inbox, considering, active, waiting, paused, completed, abandoned.

### Friction point

An observed impediment to a desired outcome.

Key attributes: observation, friction type, affected outcomes, evidence,
frequency, severity, suspected causes.

### Constraint hypothesis

A testable belief about what currently limits an outcome.

Key attributes: causal chain, evidence for and against, confidence, current
status.

### Intervention

A proposed change intended to relieve a constraint.

Types include elimination, simplification, behaviour change, environment
change, automation, delegation, learning, schedule change, and purchase.

### Experiment

A bounded test of an intervention.

Key attributes: hypothesis, intervention, baseline, success condition, start
and end dates, cost, result, learning, decision.

### Observation

A dated fact or self-report used as evidence. Observations must remain distinct
from interpretations.

### Review

A daily, weekly, monthly, or milestone-based assessment of progress, balance,
capacity, and constraints.

### Decision record

A durable explanation of a consequential choice, alternatives, evidence,
trade-offs, and expected consequences.

## Important relationships

- Objectives affect one or more life areas.
- Projects advance objectives.
- Commitments consume capacity and may support projects or protected areas.
- Friction points impede outcomes.
- Constraint hypotheses explain friction points.
- Interventions target constraint hypotheses.
- Experiments test interventions.
- Observations provide evidence for experiments and reviews.
- Reviews change priorities, postures, and active constraints.

## Derived concepts

- **Available capacity:** time and energy remaining after fixed and protected
  commitments.
- **Current bottleneck:** the supported constraint hypothesis most limiting the
  primary objective.
- **Leverage:** expected system-wide benefit relative to cost, risk, and
  maintenance burden.
- **Balance risk:** likelihood that progress in one area harms a protected area.

