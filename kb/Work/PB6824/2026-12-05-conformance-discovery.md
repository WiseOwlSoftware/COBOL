---
id: PB6824-lead-conformance-discovery
kind: analysis
title: "PB6824 lead - xunit discovery of the Conformance suite costs 45-65 s a start, three starts a gate"
status: open
severity: MAJOR
area: gate
process_only: true
related: [PB6824]
filed: 2026-12-05
tags: [wiseowl-cobol, work, gate, performance, discovery]
---
# Conformance discovery is the remaining fixed cost

**Evidence (measured 2026-12-05, Debug, unchanged tree).** `dotnet test <Conformance.dll> --list-tests` 44.2 s and 54.3 s (30,244 cases); a preflight host that runs 5 cases takes 65.3 s wall, so a start is nearly all discovery. A gate with a Conformance target starts it three times (listing, preflight, population): about 150 s of CPU, two of the starts on the critical path (listing and preflight run together, the population after them).

**Fix shapes.** (1) Find why discovery of 30k rows costs 50 s (the row source enumerates and serializes each row; a profile with `dotnet-trace` over `--list-tests` names it) and make it cheap at the source. (2) Fold the preflight into the population host: the orderer already runs named classes first; a stop-at-first-red-of-these-classes switch in `tests/_shared/Gate` ends the host at the first red preflight case, and the listing's independence check stays. Both keep every verdict; (2) needs `Legs.preflight` and the trx accounting (`PassCarry`) reworked, and so a full gate to prove.

**Sites:** `tests/_shared/Gate/`, `tests/WiseOwl.Cobol.Tests.Conformance/ConformanceSuiteTests.cs`, `scripts/gate_legs.py#Legs.preflight`, `scripts/gate.py` (the preflight and listing phase).
