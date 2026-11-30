## Entry 4171 — 2026-11-30 03:52 PST — PB6401: the gate's audits before READY and before a train's gate; PB6389, PB6330: the multiple-file-reel message names the organization, and the boolean relation's Format 2 rules have one home; The loop's endless waits: a dead agent's group, an owner hold, a refused train and a report-less refusal (PB6495, PB6496, PB6500, PB6501); The two train review findings answered; the landing's code-read check becomes a gate audit; PB2404 waits on ten 1985 code reads

### PB6401: the gate's audits before READY and before a train's gate

Two trains on 2026-11-28 went RED six times on gate audits before any test ran (RETIRED NAMES, LINE ENDINGS, CODE CITATIONS,
BUILD TARGETS). Each was a slip that one member could have seen in seconds, and each was fixed by hand on the train branch.
The implementer's "cheap audits" were a hand-copied subset of the gate's, and nothing ran the gate's audit set on its own.

The fix keeps one list. `python scripts/gate.py --audits-only` runs the gate's audit phase alone: the same lane, the same
change scope (`audit_change`, now shared with `Gate._audits`) and the same `Host.audits` over `gate_audits.AUDITS`. It prints
its own verdict line, `=== GATE AUDITS: ... ===`. The implementer definition (step 8), the dispatch-spec template, the report
template and MANDATORY-PRACTICES T1 require it GREEN before READY. `train.build` runs it on the merged train first and names
each member whose changed path a red audit spells (`audit_offenders`). It drops that member through PB6398's `mark_red` (its report
turns SPLIT under `## Train audits RED`, so no plan retakes it and the planner schedules its finisher) and rebuilds without
it, so an audit red costs no gate and no bisection. The train lane builds through the same `train.build`. A red that no member explains is left to the gate. `train.release`
now writes the gated tip as the report's HEAD and lists the commits made on the train after its build. The build-time HEAD
had kept two released trains out of the review lane until the operator fixed their reports by hand.

Tests: a new drift test, `scripts/selftests/gate/test_audits_only.py`. In four lanes the run and the gate hand `Host.audits`
the same tooling flag and change scope; the run's body names no audit; the three READY texts name the command. Train cases
100 to 120 cover parsing the real `Host.audits` output, attribution by path boundary, a build that drops the offender and
rebuilds, a red nobody explains left alone, and the release writing the tip. A mutation run of the old behaviour turned four
expectations red. The self-tests of the changed scripts are GREEN, and so is `gate.py --audits-only` on this branch.

### PB6389, PB6330: the multiple-file-reel message names the organization, and the boolean relation's Format 2 rules have one home

**PB6389 (the OPEN multiple file reel message).** Re-probed at `--std 85` on this tree: a MULTIPLE FILE TAPE clause naming a sequential
and a relative file, then `OPEN INPUT` of the sequential one, drew `COBOL6816: ... with 'REL-F', whose organization is
System.Func`2[WiseOwl.Cobol.Editions.EditionInfo,System.String]; ...` (§1985:VII.4.3.4 GR20d). `StatementValidation.CheckOpenModeForFile`
spliced the method group `member.OrganizationFace` where the call `member.OrganizationFace(data.Edition.Edition)` was meant; since C# 10
a one-candidate method group has a natural delegate type, so nothing warned. The fix calls the face with the edition in force. The
sibling sweep is now a build error: `InterpolatedMethodGroupAnalyzer` (WOCA0005) refuses a method group spliced into a string, in an
interpolation hole or as a string concatenation's operand, over the real compilation of every `src/` project. The solution builds 0/0
with it, so no other site exists; with the fix reverted it reports StatementValidation.cs(2099,70), the one. Golden:
`cases/VII.4.3@1985-OPEN-STATEMENT/pb6389-multiple-file-reel-relative-member-85`, refused at 85 with the message text pinned
("whose organization is RELATIVE").

**PB6330 (the §2023:8.8.4.2.2 Format 2 rules written twice).** Re-probed at `--std 2023`: `IF (B1 B-AND B2) > B3` drew COBOL1511 and
COBOL5995 for one fault, and `IF (B1 B-AND B2) = N` (N numeric) drew both again. `ConditionBinder.BindPrimaryBoolean` carried a copy of
the rules with its own classifier (`BoolValued`), and then reached the one relation checkpoint, `StatementValidation.CheckRelationalOperands`,
through `WrittenRelational`. The copy is gone; each program now draws COBOL5995 alone. `BoolValued` is deleted, and the binder's one
remaining question, `IsBooleanClassOperand` (the §2023:8.8.4.12.3 SR1 seed), is asked of `IntrinsicResultType.OperandCategory`. That
reader knows a boolean-result function, which `BoolValued` did not. Measured on the old ConditionBinder: `IF FUNCTION BOOLEAN-OF-INTEGER(1, 1)
= FUNCTION BOOLEAN-OF-INTEGER(0, 1) OR = ...` compiled and printed T. Now it is refused, COBOL2723, as SR1 requires ("Relation-condition-1
shall not be a boolean relation condition"; §2023:8.8.4.2.1 makes a relation of class-boolean operands a boolean one). Golden:
`cases/8.8.4.12-Abbreviated-combined-relation-conditions/pb6330-abbrev-after-boolean-function-relation`, refused at 2002, 2014 and 2023;
SR-8.8.4.12.3-1 (CONFORMS) gains it as a witness through a record_verdicts batch (GAP 1 → 1). `BooleanOperatorTests` now requires one
COBOL5995 and no COBOL1511 for the ordering and the non-boolean-operand forms. Comments that named the band's code as COBOL0844 (an
arithmetic-operand code) now say COBOL5995, and docs/CONDITIONS_EXCEPTIONS_DESIGN.md says the band is written only at the checkpoint.

**Targeted tests.** Unit (the analyzer tests, EditionCiteSlotAnalyzerTests, SoleBooleanOperand, OneRelation, EvaluateBooleanExpressionOperand,
FigurativeOperandClassifier drift tests): Passed 50 of 50. Conformance (BooleanOperatorTests, EvaluateObjectOperandFaultTests, RelationLiteralOperandTests and the
suite rows matching pb6389, bool or VII_4_3): Passed 677 of 677, the three added rows Passed in Conformance.trx.

### The loop's endless waits: a dead agent's group, an owner hold, a refused train and a report-less refusal (PB6495, PB6496, PB6500, PB6501)

The owner, 2026-11-29: "Ensure there are not other reports that will never come. I don't want more work blocked like this."
Four waits had no end, each because a reader took a record for a live owner.

**PB6495, a group with a dead agent read as running.** The re-probe found wave 20262203's six agents in account 2's Workflow
run `wf_9e122fdb-920`: every one `failed` in the run's `journal.jsonl` (the first transcript ends "API Error: Connection
refused"), five of the six worktrees removed. Each group had made its scratch directory, so `progress.py` counted it
running and mailed STALLs for two hours. The new `agent_evidence.py` reads every account's subagent transcripts, binds one to
its group by the dispatch spec name its prompt carries (`msg-w<wave>-<letter>.txt`), and takes how it ended from the
journal and its worktree from the meta file. `progress.py` now has two more states. ENDED: the newest agent ended more than
10 minutes ago and left no report. NOT STARTED: no transcript, act or report 30 minutes after dispatch, in a wave where
nothing runs. Neither counts as a STALL, and each is mailed once to the dispatching lane with its `plan_wave.py --release`
command. A release now tells every lane that no report will come. The scan of 213 groups' transcripts over seven days takes
0.6 s.

**PB6496, an owner hold read as a live agent.** `prune_worktrees.lock_kind` tells four kinds of lock apart: a hold (the
reason begins `HELD`), a live agent, a dead agent and a lock placed by hand. The survey and the planner name a hold with its
setter, its age and its reason, and a hold is re-asked on its `re-ask <date>` (default: seven days after the day it was
set). `prune_worktrees.py --holds` lists every hold and marks each one past its date as the owner's question;
`session_probe.py` prints that list. On this tree it lists four holds, and two of them are past their date.

**PB6501, a refused train carried its members for ever.** A train refused with exit 6 (now `enqueue.EXIT_REFUSED`) is
shelved by the landing lane's runner (`train.refuse`). Each member goes back to READY, except a member already refused at
the same tip, which turns SPLIT with the refusal. `live_trains` no longer carries a member whose tip moved past the tip the
train merged. Item 4, the landing checks in the implementer's audits, is PB6401's mechanism and `scripts/gate.py` belongs
to another group of this wave, so it is recorded on PB6401.

**PB6500, a report-less branch refused with no retrier.** Step 0b now lets an inert change (notes and the DEVLOG, whose gate
is the audits alone) land on its own. A refusal now names who will retry the branch, and when no lane will, it says so and
gives the command.

Self-review found that `locked()` returned a bare set, which loses the lock reason the planner must show; it is now
{branch: reason}, and the three planner tests that passed sets were updated. Targeted tests: progress, agent_evidence,
planner, prune_worktrees, session_probe, train, train_lane, land_lane (detached runner, tick, source shape) and enqueue
self-tests are all GREEN; `work.py check` reports 5525 items, all well-formed; `script_layering.py --check` PASS.

### The two train review findings answered; the landing's code-read check becomes a gate audit; PB2404 waits on ten 1985 code reads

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

