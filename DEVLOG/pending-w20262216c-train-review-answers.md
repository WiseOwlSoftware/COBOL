## The two train review findings answered; the landing's code-read check becomes a gate audit; PB2404 waits on ten 1985 code reads

Wave 20262216 group C merged the two unlanded trains whose reviews found one finding each: `train-20261129T044350Z-b2`
(PB6401, PB6389) and `train-20261130T101001Z` (PB6495 with PB6496, PB6500 and PB6501). The one conflict was in
`scripts/orchestrator/train.py`. PB6401 had given `mark_red` a section argument, and PB6501 had added `turn_split`.
After the merge, `mark_red(report, why, section)` calls `turn_split(report, f"## {section}", why)`. The merged train
self-tests (`train`, `train_lane`, `land_lane/test_detached_runner`) were GREEN: 3 ran.

**PB6401 review R1-1: a red self-test blamed every member that changed one of its inputs.** A red self-test's line
lists the inputs changed since its newest PASS, and its output includes a traceback. `train.audit_offenders` read both
as findings. Now `gate_audits.TEST_RUNS = ("SELF-TESTS",)` names the audits whose red is a failed test rather than a
finding that names its cause. The pre-check attributes nothing from such an audit; the gate's bisection decides it.
The path matcher became `train.path_offenders`, the one attribution shared with `refuse`. Test case 135 of
`test_train.py` runs the real `Host.audits` printer over a red self-test whose line names all three members' paths,
and expects no offender. A checker's red in the same run still names its member. With the skip removed, the case
fails and names all three members.

**PB6501 review R1-1: a twice-refused train turned every member SPLIT.** `train.refuse` now SPLITs only a member that
is still at its merged tip and whose changed path the refusal names. The path can appear in the verdict line or in the
landing attempt's log, which `land_lane.refuse_train` now passes as `evidence`. Every other member is READY again on
every refusal, and `refused_tips` is deleted. A repeat refusal that names no member does not loop. Every landing check
that reads the branch alone is also a gate audit, so the next train's pre-check or gate attributes it.
`test_train.py` case 105 checks three things:
- a second unnamed refusal leaves both members READY;
- a log line naming `src\B.cs` SPLITs only `b-b`;
- paths are measured only for members still at their merged tip.

**Branch review R1-1 of this group (round 1): a passing check's warning still blamed a member.** `land_lane.refuse_train`
passed the WHOLE landing log as evidence, and `enqueue.py land` prints landing_check.py's in-flight overlap warnings
(`⚠ landing check: edits <path>#<member> with <worktree>`) before the refusing check runs. On the real refused train
log of land-lane attempt 001320, `path_offenders` over the whole log named all three members; only the SymbolTable one
was refused. Now `enqueue.run_checks` says a `CHECK_MARK` line before each check (the real runner flushes stdout first,
so the mark precedes the check's output), and `enqueue.refusing_output` returns the lines after the last mark up to
enqueue's own refusal line; `refuse_train` passes only those. Over that log with a mark inserted, only `symtab` is
named; a log written before the marks yields no evidence, so a refusal then blames nobody. Case 105 now builds its log
through the real `run_checks` (a passing check's warning names `src/A.cs`); with `refusing_output` mutated to return
the whole log the case is RED. The enqueue self-test pins one mark per check.

**PB6401's addendum (from PB6501 item 4): the landing checks run in the audits.** `CODE READ LANDING`
(`scripts/spec/code_read_landing.py`) joins `gate_audits.AUDITS` and `gate_audits.BASE_SCOPED`; `Host.gate_form` hands
it `--base <the gate's base>`. It takes 10 s here. `work.py check` and the two rename audits were already gate audits.
`devlog.py check` stays a landing check only, because it refuses a pending entry. `test_driver.py` now checks the
BASE_SCOPED form.

**PB2404 (move IntegerOperandRules, IntegerSlot and IntegerSlotKind to compiler.binding).** The move was made in
`dedc35551f` and built with 0 warnings and 0 errors. The new audit then refused it: `code_read_landing.py` exit 1,
because ten stored 1985 code reads name `IntegerOperandPass.cs#...` members that the move relocates. Redoing a read
takes a reader and a refuter, and an implementer has neither. The move was reverted (`37611659a4`) and PB2404 is now
blocked by PB6510, the planner defect that offers such a move to a plain implementer. The addendum
`kb/Work/PB2404/2026-11-30-blocked-by-ten-1985-code-reads.md` lists the ten rows and the cherry-pick that finishes the
move.
