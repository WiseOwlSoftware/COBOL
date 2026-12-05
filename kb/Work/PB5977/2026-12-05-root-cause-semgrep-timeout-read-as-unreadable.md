# PB5977: the root cause is semgrep's per-file timeout, read as "unreadable" (2026-12-05, account 1)

This file stands beside the note (CLAUDE.md rule 8). It closes the note.

**Measured.** At origin/main (2026-12-05), `python scripts/semgrep/verify.py` reported `FAIL: 7 unreadable file(s) unnamed`
(DataBinder.cs, MoveTable16.cs, CallBinder.cs, MoveBinder.cs, OoEmitter.cs, CobolCharacterRepertoire.Table.cs,
PhysicalFileTable.cs). An immediate rerun printed `PASS`. Three forced parses (`unreadable_files`'s own command) were then
classified by `errors[].type`. Every run had the same five whole-file `Syntax error` / `Other syntax error` entries, which
are exactly the five files `WHOLE_FILE_UNREADABLE` names. The third run added one entry, `Timeout`, `Timeout when running - on
src\WiseOwl.Cobol.Compiler\CodeGen\Roslyn\RuntimeApi.cs`.
(Logs: `E:\COBOL-coord\scratch\acct1-85a\semgrep1.log`, `semgrep2.log`, `semgrep-types.log`.)

**Cause.** semgrep's `--timeout` defaults to 5 seconds per rule per file, and it runs 14 jobs. Under gate load the largest
files exceed that limit. `unreadable_files` counted every non-partial error that named a path as a whole-file parse failure,
so a timeout became an "unreadable" file. That is why every addendum here saw a different set: IntrinsicArgumentRules.cs,
DiagnosticCatalog.cs ("fails only inside the full scan"), DataBinder.cs, IntrinsicBinder.cs and RuntimeApi.cs. None of
those files is a parse limit. The same function fed `scripts/arch/r2_inputs.py`, where a timed-out file was excused from
the invariant scan's "rule did not run" stop, so that file's rules silently did not run in an R2 review.

**Fix (branch `pb5977-semgrep-timeout-not-unreadable`).**
- Every scan runs with `NO_FILE_TIMEOUT` (`--timeout 0`): `verify.run`, `verify.unreadable_files` and `r2_inputs.run_semgrep`.
  `verify.scan` is the one way any script runs semgrep: it carries `--timeout 0` and bounds the whole scan by `SCAN_LIMIT_S` (900 s), exiting when that runs out (the branch review R1-1: `r2_inputs` had lost its bound).
- Only `PARSE_FAILURE_TYPES` (`Syntax error`, `Lexical error`, `Other syntax error`) make a file unreadable
  (`is_parse_failure`, `whole_file_failures`).
- Any other non-partial entry from the forced parse (a timeout, out of memory, a fatal error) stops the caller and names
  the entry. It never counts as a measured unreadable file.
- `verify.py --self-test` pins each arm.
After the fix, three real runs of `verify.py` on the tree each printed `PASS`.

**The note's last question** was why no gate runs `verify.py`. `toolchain.env` records semgrep as local only ("CI runs
none"), because it cannot install on the project's Python 3.15. Whether to wire the now deterministic check into
`gate_audits.py` is a separate decision with its own cost, filed as kb/Work PB6777.
