# PB6103 addendum 2026-12-01 - the same mechanism, two more reds (PB6229, PB6542)

Source: `E:/COBOL-coord/scratch/reports/w20262228a-PB6229-report.md` line 53; `w20262228c-PB6542-report.md` lines 54-67.

Two reports saw `scripts/hooks/test_forbidden_commands.py` fail 2 of 400 (398/400) in the Linux gate's selftests leg:
`[unit] git push https://github.com/WiseOwlSoftware/COBOL x` and `git push --repo=https://github.com/WiseOwlSoftware/COBOL`,
GREEN on Windows, on branches that touch no hook:

- PB6229 (`w20262228a`, HEAD 7d73773cd): `bash scripts/linux-gate.sh --legs unit,conformance --nice`.
- PB6542 (`w20262228c`, HEAD 1f9d97df4): `=== LINUX GATE: RED (failed or not run: selftests; HEAD 1f9d97df4; ...) ===`; unit 43629/0 and
  conformance 29889/0 GREEN. The selftests leg ran because the diff touches a script. The report reads
  `forbidden_commands.py#_push_destinations` comparing the push URL with `git remote get-url origin`, a local path in the clone
  `scripts/linux-gate.sh` makes.

**Same as PB6103, not a new mechanism.** PB6103 names the identical two cases and the identical cause (the hook judges the GitHub URL
against the clone's own `origin`; the self-test states the verdict as a literal). It differs from PB6136 (landed): PB6136 added the
push scan that calls `_push_destinations`; the failing cases are the self-test's fixture assumption, which PB6136 did not change.

**What the reports add.**
1. The red recurs for ANY branch whose diff touches a script, so it repeats per landing until PB6103 lands.
2. The PB6542 report puts the fix at either the clone step of `scripts/linux-gate.sh` (set origin's URL to the real remote) or the
   fixture. PB6103's reading is that the hook is correct in a local-path clone and the literal expectation is wrong (build the
   expectation from `THIS_ORIGIN`, as the fixture's other cases do); settle the two readings when PB6103 is taken.
3. The PB6229 report guessed `_is_this_repo` / `_push_urls`; the functions are `_push_destinations` / `_pushes_elsewhere` (PB6103).
