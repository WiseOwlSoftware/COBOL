## The gate names a post-build step killed from outside, and the filter-population self-test asks each question once

PB6833. A gate (pb6830-unit-key, 2026-12-05) passed every population and died with no verdict after its post-build
`filter_population.py --self-test` ended with exit 143 at 2076 s.

Re-probe: `filter_population.py --self-test` made 22 `dotnet test --list-tests` discoveries, 9 of them distinct; 17 listed
the 30,000-test Conformance assembly (30-45 s at rest), 644.7 s in all.

Fixes. (1) `gate_host.killed_by_signal` / `killed_line`: a child that ended by a signal (negative code or 128+N) gets a verdict
line `=== POST-BUILD SELF-TESTS: KILLED by signal 15 after N s (exit 143) ...` in `Host.built_self_tests`, and the same for
an audit in `Host.audits`; the RED reason the record parses is unchanged. Golden: `scripts/selftests/gate/test_lanes.py`
`case_08`. (2) The sender was not found (the run's worktree was gone); the note lists what was ruled out. (3) `memoized`
makes the self-test ask each distinct command once: 9 discoveries, the same 8 cases ALL GREEN, 644.7 s to 182.0 s at rest.
No timeout was lengthened.
