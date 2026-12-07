## Entry 4489 — 2026-12-07 11:52 PST — An implementer runs the gate's preflight classes before READY

PB6889. Four of six branches on 2026-12-07 reported READY and then went `PREFLIGHT RED` in seconds (a new architecture edge in
ArchitectureEdgesDriftTests twice; an emitted-C# snapshot not re-recorded twice), each costing a whole gate run and a fix round.

`scripts/preflight.py` runs exactly the classes `scripts/build_targets.json` declares as `preflight`, read through
`buildgraph.Graph.preflight`, one `dotnet test --no-build --filter` per declaring project, concurrently, and prints
`=== PREFLIGHT: GREEN|RED ... ===` naming each red class. RED covers a failed case, a host red with no failed case, a host with no
trx, and a declared class that ran no case; an empty declaration is exit 2. It removes `WISEOWL_COBOL_UPDATE_SNAPSHOTS` from the
hosts' environment. It is a targeted-test helper, not a gate mode (the ONE SHAPE audit): the reasoning is in kb/Work/PB6889.md.

cobol-implementer.md rule 8 now runs it, and says to re-record a moved snapshot with `WISEOWL_COBOL_UPDATE_SNAPSHOTS=1` only after
the oracle or a test proved the IL identical, naming each re-recorded snapshot in the DEVLOG. The dispatch-spec and report templates
name it. cobol-finisher.md has no pre-READY list (a finisher runs the real gate, preflight included), so it is unchanged.
DESIGN-test-build-ci.md 3.14.15 states the rule.

Self-test `scripts/selftests/preflight/test_verdict.py`: a failing declared class is RED and named, all passing is GREEN, an empty
declaration is NOT RUN (exit 2), a declared class that ran no case is RED, and the real targets file yields declared classes.
No snapshot was re-recorded.

Round 1 (review of 7333ab1829): the first cut ran `dotnet test --no-build --filter` in its own environment. It now runs the
way the gate does. It builds first (`Host.build`); each declaring assembly's host is `Host.run_host` on the gate's retry file
in `gate_host.host_env`, which drops every WISEOWL_COBOL_* variable (the first cut kept WISEOWL_COBOL_UPDATE_LISTING_SCHEMA,
so `ListingJsonSchemaDriftTests` rewrote its schema and passed); and the trx is read by `gate_legs.read_preflight`, the one
copy of the RED rules that `Legs.preflight` now calls too. The filter guard and the TRX_WRITERS row went away with the
`--filter` run. Rule 8 runs preflight LAST on the committed head beside `--audits-only`, and the re-record rule is
DESIGN-test-build-ci.md 3.3's, with a table of every switch (snapshots, diagnostic snapshots, listing schema, NIST files).
check_practices.py requires `scripts/preflight.py` in the implementer definition and the dispatch template. New self-test
cases: a caller's UPDATE switches still give RED, and a failed build gives RED with no host started.

