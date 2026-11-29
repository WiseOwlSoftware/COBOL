## Entry 4119 — 2026-11-28 18:50 PST — The architecture census computes DESIGN-architecture-review §8.2 rules 2 and 3 (PB2351); The token-stream and parse-tree oracle: every grammar wave now has its differential (PB2350); kb/Work: the resume unit of 2026-11-28 decides the branch survey's DECISION rows; The loop runs the train cycle itself: train_lane.py, stepped by every landing-lane tick (kb/Work PB6398)

### The architecture census computes DESIGN-architecture-review §8.2 rules 2 and 3 (PB2351)

**What was missing.** §8.2 rule 6 asked the census to compute rules 1-3 so their counts stop being text scans; only
rule 1 (`folderNamespace`) was computed. Re-probed on this tree: neither `tools/ArchCensus` nor `scripts/arch/census.py`
carried any accessibility, base or file-name fact, the newest record (`bf3660ef65bc`) had no layout column, and
`file_census_notes.py` knew no rule 2 or 3 kind, so the design's "178 multi-type files, 22 misnamed" were still the R1
text scan and no note could be filed for them.

**The facts (host).** `RawType` gains the type's declared `Accessibility`, its direct `Bases` (the base class unless
object, ValueType or Enum, and the interfaces its own base list names; a record's synthesized `IEquatable<itself>`
excluded) and `Closed` (the C# `closed` modifier, read from the declaration's syntax). Two new rule-fixture arms plant
a closed root, a leaf, a record, an interface, an enum and a generic base and read both facts back; the first run
caught the synthesized `IEquatable` and the fixture now pins its exclusion.

**The rule (census.py).** `file_layouts` is the one statement: per authored file, its top-level types, the public ones,
the ones it is named for (`names_file`: the stem is the type's name, or the name and a partial's concern), and its
family. A public type beside the file's own type is in the family when it names that type as a direct base (the rule
`SharedHarnessLayoutDriftTests` already held for tests/_shared/). A file named for none of its types is a family file
of a closed root declared elsewhere when the one `closed` base most of its public types share, at least two, is that
root. That is the design's `BoundCall.cs` example, leaves of `BoundStatement`. The first census run required all
public types to share the root, which made `BoundCall.cs` misnamed because of its `BoundCallArg`; the second makes
`BoundCallArg` the one stray, the companion case only the Move wave can judge. Rule 2 breaks when more than one type
is public and one is outside the family; rule 3 when the file is named for no type and is no family file. The record's
type table gains `files`, `publicTypesInFile` (one count per file) and `fileNameMatches` (null for a nested or
generated type), its summary `authoredFiles`, `multiTypeFiles` and `misnamedFiles`, and the findings one
`multi-type-file` or `misnamed-file` entry per file. These are the kinds the targets record's `BoundTree.cs` claim
names. Five new self-test arms.

**The filing (file_census_notes.py).** Both kinds file one note per (kind, folder), because a split or rename inside
one folder keeps every namespace. They file ONLY with `--targets`: without the design claims, `BoundTree.cs` (claimed
by PB2393/PB2394) would be filed twice, so a run without it reports them `layout-needs-targets`. A claim on a path the
tree lacks is now refused, as a step's file already was, because it would match no finding. The self-test drives all
of it.

**The record.** Census `ea506a02d2de` (RECORDED): 1,075 authored files, 186 break rule 2 (in 35 folders) and 32 break
rule 3 (in 19), so filing them would make 54 notes. `architecture-edges.json` is ratcheted to the record
(`WISEOWL_COBOL_ARCH_EDGES_RATCHET=1`); only the key changed. DESIGN-architecture-review §8.2 rules 2, 3, 5 and 6 and the
§8.7 row now carry the computed rule and counts.

**Not filed yet.** The one targets record names 116 paths the tree lacks (pre-PB3837 `Cobol.Net.*` names, and files
later waves moved), so `--targets` refuses today. Refreshing it is a design-record task, reported as a lead.

**Self-review.** Architecture: the host reports facts only and `census.py` owns the policy. `simple_name` is now shared
with `responsibilities` instead of a second copy. The tests/_shared rule stays in its drift test until the columns
reach the reader projects (§8.2 Tests). Full code: the family arms agree between the census and the drift test for an
own-type family. Performance: one pass over the types, with no hot path. Duplication: none added.

**Tests.** `census.py --self-test` PASS (35 arms); `ArchCensus --self-test` PASS (7 arms); `file_census_notes.py
--self-test` OK / R2 OK; RepoDrift `ArchCensusDriftTests|ArchitectureEdgesDriftTests|ArchReviewFleetDriftTests|
SelfTestArmSource` 19/19 passed. The new `TheNewestRecord_ComputesTheLayoutRules` was red on the old record ("has no
column for [files, publicTypesInFile, fileNameMatches]").

### The token-stream and parse-tree oracle: every grammar wave now has its differential (PB2350)

DESIGN-architecture-review §4 item 3 asks that every grammar or lexer wave prove it changed no token and no tree. It
was the one unbuilt part of the behavior-neutrality contract, and §8.4 and §8.7 kept every grammar wave behind it
(PB2143, PB2145, PB2146, PB2333, PB2410). This landing builds it as the second observation of the §4.1 population.
That population is the same enumerator, the same compiles and the same scratch directories.

**The mechanism.** Every reading of COBOL text gets its lexer, its prepared stream and its parser from `CobolTokenStream`
(PB2735's one place, held by `TokenStreamPreparationDriftTests`). So the observer sits there:
`IReadingObserver` (Frontend, internal, an `AsyncLocal` only the observing compile sets) is told of each lexer, so it can
hear that lexer's errors, of each stream `Prepare` returns, and of each parser, so it can attach a parse listener. A
product compile reads one null per lexer, stream and parser. The test side, `ParseReadings` (Conformance), writes each
stream when it is prepared: index, type, channel, offsets, line, column, quoted text, then the last lexer's errors and
its final mode and mode stack, which is PB1715's replay form. It writes each tree when its outermost rule exits: the
rule and its syntax-error count, then the shape one node a line, or `SLL bailed at @n` for the speculative pass. The
host's new `parse` verb gzips the blobs. `capture_oracle.py --parse` writes `TestResults/arch-oracle-parse/<commit12>/`
with a manifest of kind `parse`, and `compare_oracle.py --parse` prints `TOKENS`/`TREES` per case and
`=== PARSE-ORACLE: IDENTICAL|DIFFERENT`. A manifest that names no kind is an emit capture, so every older baseline
still compares. Nothing is committed (PB3107).

**What the first capture found.** One reading was order-dependent. The keyword probe (`CobolKeywordTokens.LexProbe`) is
memoized for the process, so only the first case to ask about a word would have carried its stream. It now runs
`IReadingObserver.Unobserved`. A plant that removed the suspension turned `AMemoizedProbe_IsNoReadingOfTheCompile` red
(1 failed, 4 passed).

**Measured.** The full population was 23,833 cases, 26,061 streams, 11,803,003 tokens and 27,454 parses (26,394
`compilationUnit`, 614 `compileTimeOperandFragment`, 405 `constantConditionalExpressionFragment`, 25
`displayDirectiveFragment`, 15 `classDefinition`, 1 `interfaceDefinition`), with 1,146 SLL bails, 1,184 parses with
syntax errors and zero lexer errors, as `LexerTotalityDriftTests` requires. It took 98 s at 12 jobs. A second capture
at 5 jobs gave `=== PARSE-ORACLE: IDENTICAL — 23833 cases`. A planted grammar node (`PROGRAM_ID DOT` →
`PROGRAM_ID pb2350PlantDot`) gave `=== PARSE-ORACLE: DIFFERENT — 8 of 8 cases differ`, every one `TREES` and none
`TOKENS`, and each `--diff` showed the new node.

**Pins.** `ParseOracleDriftTests` (Conformance, 5 cases) checks five things. A directive's fragment reading is observed
beside the whole-group parse. A memoized probe is no reading. Observations are repeatable and portable over a golden,
a refusal, a NIST program and a matrix cell. Sections are well formed. A lexer error is observed with its stream.
`scripts/selftests/arch/compare_oracle/` covers both kinds' comparison and the kind-mismatch refusal. Docs:
DESIGN-architecture-review §4.2 (new) and §8.4/§8.7, plus DESIGN-listing (the front end now grants
`InternalsVisibleTo` to Conformance too), DOC_INDEX and README.

The product hook is neutral: `compare_oracle.py` (emit) against the base 8cd20505f2 gave `=== ARCH-ORACLE: IDENTICAL — 23833 cases (baseline 8cd20505f259, new 46fa22d887e7)`, the base's manifest naming no kind. No inventory row moved. PB2350 lands with `closes_rows: []`, as an instrument note.

### kb/Work: the resume unit of 2026-11-28 decides the branch survey's DECISION rows

The branch survey (`prune_worktrees.py`) showed 11 DECISION rows. The resume unit read each one's report, review record and git ancestry:

- `worktree-wf_bfd20f03-a44-2` ABANDONED: `worktree-wf_b4c2565d-c5e-2` replayed it (`git cherry` leaves one commit unmatched, and the replay carries that commit's content).
- Finish (a finisher planned by plan_wave.py): c5e-2 (PB2306, PB2335), c0a-2 (PB2324), c0a-4 (PB2312), c0a-5 (PB2316), c5e-10 (PB6301), c5e-8 (PB6305).
- A finisher answers the round-1 review findings on a59a4c5f (PB6219) and aa5a72e7 (PB6342).
- Held: c3a-1 (PB2737). It merged the 2002-frozen 0ee-22 (PB5674, PB6167), so its worktree is locked with the same hold.
- closed-hierarchies-wave1 was already decided (land) in kb/Work/PB6168 on 2026-11-27.

### The loop runs the train cycle itself: train_lane.py, stepped by every landing-lane tick (kb/Work PB6398)

**The defect.** PB6357 made READY branches land only in trains and made `enqueue.py land` refuse a non-train branch while
one waits (exit 18, TRAIN WAITING, which the landing lane retries once none waits). Nothing in the loop ran the commands that
end that wait (`train.py plan|build|release|bisect|record`): a grep of scripts/orchestrator found `train` imported only by
`enqueue.py` (the refusal) and `land_lane.py` (the wait). Every landing deadlocked behind the READY branches; on 2026-11-28
land-lane attempt 001286 on worktree-wf_cfb955a1-5a7-35 ended exit 18 with four READY branches waiting, and the operator
built trains by hand.

**The fix.** A deterministic train lane (no model, no agent turn), `scripts/orchestrator/train_lane.py`, stepped by
`land_lane.tick` after its stops and before its landings (`step_trains`, never fatal). One train cycle at a time
(`<coord>/train-lane/cycle.json`): plan (N waiting, a free gate slot, or the oldest READY report older than the new
`model_rules.json` `train.max_wait_min`, 60), build, ONE detached `landing`-class gate of the train's worktree, release and
record on GREEN, shelve and bisect on RED (each GREEN subset released as its own train, the red member's report turned SPLIT
so the wave planner plans its finisher), and on a gate with no verdict one relaunch, then shelve, mail the account's lane
and hold an hour. train.py gained `live_trains` (a pending or released train carries its members: they wait for no train,
in the planner and in the solo refusal), `shelve`, `mark_red`, `release_train` and `record_built`, each the one copy the
verbs and the lane share. DESIGN-orchestrator-loop.md section 17.6 and rolling-wave.md "Trains" describe the lane.

**Two siblings.** `train.py plan` re-proposed the members of a train released but not yet landed (train
20261129T010941Z): `plan`, `build` and `waiting` now leave out every branch `live_trains` carries, a released train
included. `train.py record` counted every train as 1 gate (`gates` = 1 + bisect gates), though that train ran 3 (two
RED, fixed on its branch, then GREEN): `train.record_outcome` counts the GREEN or RED gate runs of the train's own
worktree (`counted_gates`, REUSED and NOT RUN left out) as `own_gates` in landing_measure's record.

**Tests.** scripts/selftests/orchestrator/train_lane/test_train_lane.py, 12 cases over planted effects and scratch report
files: the plan's three triggers and its wait, GREEN, a RED train of four bisected to its red member in two subset gates, a
red train of one, no verdict twice then the hold and its expiry, a refused release, a bisection whose member moved on, the
train files (`live_trains`, `shelve`, `mark_red`), the tick stepping the lane after its stops, and the drift test: every
command a refusal, wait or train report names is in `train_lane.STARTED_BY`, reached from `step`, and `step` from the tick.
Every case fails on the old tree (there is no train lane). Self-review: one mechanism per job (the lane calls train.py's
functions, never a second copy of a rule), the gate's outcome read from the gate's own records (`gate_busy`, `gate_runs`,
`gate_verdict.read_verdict`), and no every-tick retry of a host that kills gates.

