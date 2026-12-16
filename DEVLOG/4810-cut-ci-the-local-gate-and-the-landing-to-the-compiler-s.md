## Entry 4810 — 2026-12-15 20:52 PST — Cut CI, the local gate and the landing to the compiler's build and tests

The owner: "The new guidance must also apply to github's CI.CD pipeline." and, when main's merge groups went red on
process checks, "MAKE THE PROPER CHANGE! Not necessarily the smallest ... Get the new system to main."

Main's merge groups were red on the process machinery, not the compiler: the `audits` job refused an unstamped
`DEVLOG/pending-doctrine-light.md`, and the `landing_rules.py` and `test_tree_audits.py` self-tests pinned the shape of
jobs the doctrine retired. This change removes that machinery rather than editing it to match (kb/Work PB7234).

- **build-and-test.yml** keeps the build and the compiler test populations on Linux (16 Release shards, plus the NIST
  goldens at `--std 2023 --permissive`) and Windows (8 Debug shards, skipped per target when `ci_plan.py` finds a
  recorded local-gate pass at the merged tree's key), the caches, `supersede`, and `ci-gate` with its union check. The
  220-line `changes` decision is three rules. Deleted: the `audits` job, the three script self-test jobs, the drift
  step and the inert-lane watch.
- **nightly.yml** keeps the NIST guard, the GnuCOBOL differential (run directly), the 1985 suite against its record,
  Windows runner drift and the two oracle censuses.
- **The local gate** runs four audits, each guarding what the tests read or the compiler emits: BUILD TARGETS,
  CONFORMANCE SUITE, EDITION GATES, RULE CHAINS. No script self-test runs in it; `scripts/self_tests.py` is a hand tool.
- **The landing** no longer stamps a DEVLOG entry or waits on a predecessor's entry; `landing_rules.py` and its tests are
  deleted. An unstamped pending entry, like this one, is harmless.

Measured before: merge groups took about 11 to 15 minutes; the audits job about 4 minutes and the self-test jobs 5 to 8
minutes each, all in parallel with the shards, so the wall time drops only a minute or two while the runner minutes per
group drop by roughly 25 to 30. A docs-only merge group now runs the Linux matrix (about 110 runner-minutes), the price
of dropping the inert lane.

Deferred: the now-uncalled `stamp` and `check` subcommands of `scripts/devlog.py` (PB7234 says why).
