## Entry 4650 — 2026-12-10 21:26 PST — Ten open 1985 notes examined: three land, six get a recorded decision, one is cleared

Owner priority: finish 1985. Ten notes were read whole with their addenda and each took one of three paths.

**Landed (code).**
- PB6210: `cite.py --find` printed the printed label path (`§2002:9.3.5 2)`, `§1985:p.XI-18 (6) b.`), which `--check` refuses. Each hit now prints the clause and the designator of the catalog unit that holds the hit's own line (`§2002:9.3.5 GRL2.2  [printed 2)]`, `§1985:XI.4.4.4 GR6b  [printed (6) b.]`), with the printed path as a reading aid. A new self-test case round-trips every hit of four queries (1985, 2002, 2023 twice) through `resolve`; five existing cases that pinned the old form pin the `[printed ...]` part. `cite.py --self-test`: PASS.
- PB6516: `InitializeLaneDriftTests.StepPattern` sees switch-expression arms, property-pattern arms, `OfType<Leaf>()`, `Cast<Leaf>()`, `is not`, `or`, `and` and `as`, each with a witness and a `DoesNotMatch` for the visitor's `Visit(Leaf x)`. The wider scan found a hand dispatch at once, `ValidateEmitter`'s `Steps.OfType<ValidateLoop>()`; it asks the generated `IValidateStepVisitor` now.
- PB6382: the two READ binders bound INTO, AT END, the lock brackets and the Format-1 INVALID KEY screen line for line. `ReadPhraseBinder` binds them once; `BoundRead` and `BoundKeyedRead` carry one `ReadLockBrackets Locks`; both emitters read it. Each arm binds at the same points as before, so diagnostics keep their order.

**Decided, scheduled (addenda, no code).** PB6230 (design the identification point first), PB6242 and PB6244 (one `FrontendResult` carrying the debugging-mode fact, then four extracts), PB6245 (move verbatim and re-site four 1985 code reads; unify the raise with its re-reads), PB6321 (`ElementaryMoveConverter` with its five 1985 re-reads), PB4696 (blockers PB6049 and PB3178 are landed; 5,358 NIST units still owed, NC first). Each is behavior-neutral and each is proven only by the oracle and a gate of its own, or needs the two-agent code re-read an implementer cannot supply.

**Cleared.** PB6838, the umbrella decision, states it changes no verdict and keeps the C# byte-identical; its editions are set empty (`work.py set-editions`, with the reason), and its packages carry their own.

**Comment history.** The ride-along: parenthetical note ids and dates removed from the benchmark, collation, runtime, fuzz-brief and orchestrator unit prompts by `comment_history.py strip` and by hand. The planner self-test's `PBn` ids are fixture data its assertions read and stay.

