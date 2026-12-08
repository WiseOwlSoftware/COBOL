## Entry 4450 — 2026-12-06 11:37 PST — PB6837: the nightly goes green again, and a job made faster can reset its duration window

The nightly had been red since 2026-12-04, for three reasons:
- **Toolchain:** gh, uv and semgrep were each one release behind. They are bumped in toolchain.env and on the dev box.
- **Shard weights:** 66 test classes were unweighted, most of them new with the back-end split. The weights are regenerated: 1,461 classes.
- **Job limits:** the runner-drift Windows job still showed its 25-minute runs from before PB6829 cut the legs to about 11 minutes.

The job-limit fix is in the check itself. `ci_bounds.py` now honors a per-job comment, `# ci_bounds: durations since <day> (<why>)`, which drops that job's older runs from its 20-run window, instead of forcing a limit raised to fit a cost that is gone. The self-test covers the reset, its boundary day and the malformed forms. DESIGN-test-build-ci.md §1.4 states the rule.

