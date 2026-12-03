## Wave 20262277 A: four stranded branches carried onto main in one branch, one train red fixed at its root

Wave 20262277 group A was a finisher. Five predecessor branches had returned SPLIT with finished work that never landed. Four of them are carried here:
worktree-wf_af497aee-26c-3 (PB5610, PB5686, PB6071), worktree-wf_af497aee-26c-8 (PB5716, PB5685, PB5704),
worktree-wf_2fd6cbd8-660-2 (PB5674, PB6436) and worktree-wf_bd30c11f-c3a-1 (PB2737, its two own commits only). The fifth,
worktree-wf_05bb8d55-c0a-5 (PB2316), is not carried (below). The branch also merges train-20261203T001030Z (PB6706, PB2622,
PB6685), as the dispatch asked. Each predecessor's entry stays beside this one; this entry says what the carrying changed.

**Main had moved under every branch.** `ActivationRelations` is now `ActivationMatch`, `ArgumentConformance`, `ActivationSignature`
and `ReturningConformance` (kb/Work PB6606), so PB5686's `NameBoundParameterViolation` went into `ArgumentConformance` beside
`CallArgumentViolation`, the relation it delegates to. Its typed-lane signature took main's `setRules` parameter as well as the
dialect level. Main had used DialectBehavior 61 to 77 and VCR rows 7.117 to 7.133, so the carried behaviours were renumbered:
`MethodResolutionBySignatureMatch` 78 (VCR 7.134), `ActiveClassRaisingAgreesOnFactory` 79 (7.135) and `SetIndexOutsideTableStored`
80 (7.136). The facts file and the 2002 lineage screen were regenerated from the tree. The runtime major went to 39 through
`abi_pin.py bump --runtime-major`, because PB6436 removes public members. The citation baseline was rewritten for the moved lines (1842 entries, none added).

**PB5704 was not carried; it is retired as a duplicate.** Main's kb/Work PB6107 had landed the same defect first through
`ExceptionNameRule.NameInEdition`. Re-probed on this build at `--std 2002`, the note's two repros print `CAUGHT=EC-PROGRAM-NOT-FOUND`,
`W=[INIT]` and `F-CAUGHT 01=EC-PROGRAM-ARG-OMITTED`, `W=[----]`, the expected lines. Carrying the branch's second mechanism
(`DialectBehavior.ActivationExceptionsSplitByElementKind`) would have left two answers to one question. So the squashed diff of
26c-8 was applied without PB5704's half, and PB5716's and PB5685's shared-file hunks (EcBinder, ProgramTable, ProgramRegistry)
were ported onto main's code by hand. Main had also split `w59h_non_cobol_names_not_found` under PB5703, so the branch's 2023
copy of that golden was dropped.

**The train red PB5674 drew is fixed at its root.** Train 20261130T161940Z went RED on `ValuesLayerRaiseDriftTests` (CobolIndex
9 ambient reads, measured 5). PB5674's 2002 table-range raise read `ExceptionState` from inside the values layer, which kb/Work
PB6247 forbids. The raise is the SET statement's raise-and-decide, so it moved to `Runtime/Verbs/SetIndexTableRange`
(`WithinTable`, `AugmentWithinTable`), above the values layer. The emitter calls it through `RuntimeApi.IndexWithinTable` and
`IndexAugmentWithinTable`. Its two 2002 rows were re-sited by batch, and `CobolIndex` is back at its measured 5.

**PB2316 was carried, then reverted.** The CobolReport extract built and passed Unit and RepoDrift. Then the gate audit CODE READ
LANDING went RED: the move touches 71 stored 1985 code reads (9 pure re-sites and 62 owed a reader and a refuter, kb/Work PB6614).
So it was reverted to keep the eight behaviour notes landable. `kb/Work/PB2316/2026-12-02-owed-1985-code-reads.md` gives its
finisher the four steps, and `worktree-wf_05bb8d55-c0a-5` still carries the work.

**Not done:** PB5580 (CLASS-ID multiple inheritance). Its own design addendum sizes it as several mechanisms, each needing a full gate,
so it is left open for its own campaign starting at slice (a). It is not held on this branch.

Targeted verdicts after the revert: Unit `Passed! - Failed: 0, Passed: 44092`; RepoDrift `Passed! - Failed: 0, Passed: 273`;
Conformance, filtered to the group's goldens, the re-filed OO goldens and the Report Writer, SET, CANCEL, EXIT, GOBACK and FLAG
clauses: `Passed! - Failed: 0, Passed: 2129`.

**Re-carried onto main d31be43835 (wave 20262279 A).** The branch above (head 0b9800330d) never rode a train that landed. Its 16
commits were cherry-picked onto d31be43835 with no conflict. The Debug build is 0/0. Targeted verdicts: Unit `Passed! - Failed: 0,
Passed: 44103`; RepoDrift `Passed! - Failed: 0, Passed: 273`; Conformance filtered to the group's goldens and the OO, Report Writer,
SET, CANCEL, EXIT, GOBACK and FLAG families `Passed! - Failed: 0, Passed: 5189`; `generate.py --check` GREEN; semgrep PASS.
PB2316 and PB5580 stay open for the reasons above.
