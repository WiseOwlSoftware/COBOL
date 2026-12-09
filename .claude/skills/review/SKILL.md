---
name: review
description: Use when asked for a code review, architecture review, performance review, or duplication/efficiency analysis - the four review dimensions the owner requires, run as parallel agents with project-specific criteria and adversarial verification.
---

> ⛔ **BASE SKILL FIRST.** Invoke `brent-tools:review` (Skill tool) before reading on — its steps (target, free
> checks, triage, calibration, parallel dimension agents + specialist agents, adversarial verification, sibling sweep,
> report format) are the procedure. If the plugin is not loaded (a cloud session receives no project marketplace),
> Read `tools/claude-skills/skills/review/SKILL.md` instead (`git submodule update --init tools/claude-skills` if the
> path is missing). THEN apply this overlay: the project's review rules, which the base's "Project hooks" section
> says to honor as hard criteria. It wins on conflict. Pinned: **brent-tools 1.22.0** (`tools/claude-skills`,
> kb/Work/PB1699). Project context: scale=long-lived, consequence=high.

# Review

The owner requires **four review dimensions** because this is a commercial product with a decade-plus lifetime
(`PROMPT.md` §4, memory `project_required_reviews`). They are continuous criteria on every change AND a
comprehensive pass once the design settles.

Generic review tooling does not know this project's rules — that a `decimal` is banned, that a bound node carrying
C# text is a seam violation, that a fix without an ISO citation is incomplete. Review against THESE criteria.

## First: run the mechanical checks — they are free

```
python scripts/semgrep/verify.py
```

Six architectural invariants from `DESIGN.md` §1.2 are already mechanized (banned numeric types, persisted
byte storage, silent TODOs, raw diagnostic literals, backend-neutrality). Anything it catches needs no human
judgment. Do not spend review effort on what a pattern already covers — and if the review finds a defect class a
rule COULD catch, add the rule (`scripts/semgrep/invariants.yml`) rather than only reporting the instance.

## The four dimensions

Run them as **parallel agents, one per dimension** — they are independent and each needs a different lens. Give each
the diff (or the subsystem) plus the criteria below.

### 1. Architecture
Folder/file layout and naming · single-responsibility, no god classes · clean phase boundaries (no semantics in the
parser, no codegen in the binder, no runtime logic in compile-time structures) · no cross-layer write-back, the
emitter never mutates the binder's model · one canonical mechanism per job, no parallel second · backend
neutrality: no C# text, Roslyn syntax, mangled identifier or format literal in a bound node or `Place`.

### 2. Full code review
Run `python scripts/spec/drift_rules.py <each changed file>` and check the change against every SPECIFIC rule it prints (a diff that breaks one is a finding even if its test was edited to pass) · Correctness against the CITED ISO rule — does the code implement the rule it names, or a convenient paraphrase? ·
sibling/paired functions agree · error handling: loud failure, never a silent no-op or swallowed exception ·
comment and doc accuracy (a comment that lies is worse than none) · idiomatic modern C# · every implemented rule
carries its exact §/GR · ⛔ **no fixed time limit in a test**: a test that compares a stopwatch reading
(`Elapsed`, `TotalSeconds`, `ElapsedMilliseconds`) against a ceiling is a finding — it measures the CI host, not the
code, and a loaded runner turns it red with no regression (`DeepNestingTests` failed twice that way; kb/Work PB1590).
Require the property instead: a work count through a test seam, an observed effect instead of a real sleep, completion,
or a growth RATIO of two readings in the same run. `NoWallClockAssertionDriftTests` enforces it mechanically.

### 3. Performance
Hot paths and allocation behavior · data-structure fit · compile throughput · `Span<T>`/`ReadOnlySpan<T>` where a
copy is being made · anything O(n²) over the corpus or the symbol table.

### 4. Duplication and efficiency
Repeated logic · two mechanisms doing one job · redundant recomputation of something the binder already resolved ·
anything a single canonical implementation should absorb. This is the dimension most often skipped and the one the
owner named explicitly.
⛔ **Repeated work in the tests and the gates is a duplication finding, never a style note** (owner 2026-10-30, kb/Work
PB4182): a test that recomputes what another test in the same run already produced — re-running a population (the suite,
the corpus, the NIST goldens) to prove two mechanisms agree, re-judging rows a partition already judged, rebuilding or
recompiling what an earlier step built — is a finding (category `duplication`), with the duplicated cost as its failure
scenario. Agreement of two mechanisms is a property of their LOGIC: require a fixture with one case per path both implement
(and a drift test that every path has a case), or a comparison against the results the first run recorded; a whole-population
cross-check belongs once in CI, never in every local gate. The same holds for a gate or script step that redoes another
step's work.

## The branch form — one DONE branch, one reviewer, the findings file (kb/Work PB3027)

Every finished fix-lane branch is reviewed ON THE BRANCH before it may land (DESIGN-test-build-ci.md §3.17.2 step 2;
MANDATORY-PRACTICES I10): the loop's review lane (`review_lane.py`, run by the landing driver, which the rolling wave
wakes when an implementer returns DONE: kb/Work PB6580) starts ONE read-only `cobol-reviewer`, and a session dispatches
one by hand for a branch it finished itself or one `python scripts/prune_worktrees.py --brief` lists WAITING FOR REVIEW
while the loop is stopped. The landing step never reviews and never fixes. The prompt gives the branch, its worktree, its
head, the implementer's report, the findings file (the lane's `<coord>\scratch\review-<branch slug>.jsonl`; any path
without a space for a hand dispatch), the reviewer label and the round. The lane's prompt also names YOUR SCRATCH DIRECTORY
(`<coord>\scratch\review-<branch slug>\`, MANDATORY-PRACTICES P16, kb/Work PB4466): every probe program, copied script or log you keep
outside the worktree goes there, never in the session scratchpad that every agent of the session shares. A probe program runs
through `python scripts/orchestrator/run_probe.py --root <that directory>\runs --std <edition> --tree <the branch's worktree>
<program.cob>`, a new directory per run, so nothing is ever deleted first (MANDATORY-PRACTICES P17, kb/Work PB5764). It also names the group's DISPATCH SPEC
(`<scratch>\msg-w<wave>-<letter>.txt`) and, for a campaign, the owner's STANDING REQUIREMENTS (kb/Work PB3359; the bullets of
the campaign lead note's `## Standing requirements`): read the spec, because the branch is reviewed against everything
the implementer was told, and a branch that lacks a requirement is a finding (category `requirement`), not a CLEAN. Run every command against the branch's worktree
(`git -C <worktree> …`, `python <worktree>\scripts\…`) and name the tool `RF` below for
`python <worktree>\scripts\orchestrator\review_findings.py`:

1. `RF start <file> --round <k> --branch <branch> --head <head> --reviewer <label>` — first, before reading the diff.
   A round whose `start` stands with no verdict (its reviewer was killed: the review lane's restart, kb/Work PB3608) is
   STARTED AGAIN by the same command; first `RF show <file> --round <k>`, and record only findings not already listed.
2. **The pass**, by yourself (no sub-agents: one branch's diff is one reviewer's work): `git -C <worktree> diff
   origin/main...<head>` and the code around each hunk; the **full code review** dimension above in full —
   `python scripts/spec/drift_rules.py <each changed file>` and every SPECIFIC rule it prints, correctness against the
   CITED rule, the sibling arms, loud failure, comment accuracy, **no fixed time limit in a test**,
   `python scripts/spec/cite.py --check "§2023:<clause>" "<text>"` on every citation the diff adds, and, for a diff that
   reaches a SORT, MERGE or file I/O path, **its abnormal and exception-path tests**. Check them against the case list
   in the I11 row of `.claude/skills/workstream/templates/MANDATORY-PRACTICES.md`, the owner's standing rule in its one
   home, and against the report's `## Owner test requirement` section. A path the change reaches with no test is a
   finding (category `test-coverage`). Then the other three dimensions where the diff warrants them (a new type or file: architecture and duplication; a hot path: performance; a new or changed test: duplication's repeated-work rule).
   The base skill's Step 6 holds for each candidate: try to REFUTE it, running its scenario when that is cheap; an
   uncertain candidate is dropped. A finding the implementer's report already answers with a reason you accept is not
   one.
3. Each surviving finding, the moment it survives: `RF finding <file> --round <k> '<one JSON object>'` with `file`,
   `line` (an integer), `category`, `severity` (critical, high, medium, low or info: what the defect does to a user's
   program or the pipeline, calibrated, never inflated to make it block), `summary` and `failure_scenario` (concrete
   inputs → the wrong result); `fix` is welcome. The tool numbers it `R<k>-<n>`; the finisher answers it by that id.
4. `RF verdict <file> --round <k> --blocking <the severities the prompt names>` (default `critical,high,medium`; the
   review lane's round after its last review finisher, `review_lane.REVIEW_FIX_ROUNDS`, passes `critical,high`; kb/Work PB3381) — CLEAN when the round
   recorded no finding of a blocking severity, else FINDINGS n (the blocking ones), computed from the file. Every
   finding stays recorded; each non-blocking one is a LEAD, printed under the verdict line: return those lines as your
   `leads`.
5. `RF stamp <report> --findings <file>` — writes `**Review:** CLEAN <label> <head>` (or `FINDINGS <n> <label> <head>
   <file>`) under the report's Status line, and lists each LEAD under the report's `## Review findings` (once), where
   the enqueue unit's clerk files it. CLEAN at the branch's tip is what lists it WAITING TO LAND
   (`prune_worktrees.py`); FINDINGS sends it to a finisher: the review lane's review finisher, or past its rounds the next wave's planner
   (`plan_wave.py`). The stamp REFUSES a report that is not finished (`reports.Report.finished`: a status line saying
   DONE, or DISCHARGED with a HEAD past its base; kb/Work PB3181): return verdict STOPPED with its refusal in the
   summary rather than edit the implementer's report. Return the verdict, the count, the head and the stamp line.

THE FILE IS APPEND-ONLY THROUGH `RF`, and a TORN file is refused (kb/Work PB3381 review R4-1, R5-1, R6-1, R6-2). The
survey finds findings files by NAME only (`review-*.jsonl`, and every file a stamp names) and never opens one to decide
whether it is one; every content problem is the reader's, and is a tear: a file that cannot be opened or read (a
directory in its place, a read denied), starts with a byte-order mark, holds bytes that are not UTF-8, does not end with
a newline, holds no record, or has a line that is not a record under `RF`'s record schema (SCHEMA: every required field
of its kind present with the right type; an extra field is allowed). A torn file is never read for a verdict: `RF
last-verdict` prints verdict TORN with its reason, file and line and exits 0, the survey reads the same answer and holds
every branch the file names, and every `RF` writer refuses it before writing, naming `RF repair <file>`. `RF` also
refuses to write a record that fails SCHEMA. Never edit the file by hand and never repair it yourself: return verdict
STOPPED with the refusal in the summary; only the operator runs `repair`.

A RE-REVIEW (round k > 1) reviews the review finisher's DIFF only (kb/Work PB3381, owner 2026-10-18: "We should not
be holding finished work this long, continually postponing it"): `git -C <worktree> diff <the head round k-1
reviewed>..<head>` (the prompt names it; when the finisher's worktree brought in newer main, only its own commits,
`git log --no-merges <that head>..<head> --not origin/main`), never the whole branch again, because the earlier
content is reviewed and is not re-opened unless the diff touches it (wave 1118: three whole-branch rounds found 5, 2
and 1 NEW findings, and the cap ended in a DECISION, not a landing). `RF show <file> --round <k-1>` lists the earlier
findings, BLOCKING or LEAD, and the report's `## Review findings` section answers each blocking one by id (fixed in a
commit, or `no_change_needed` with the reason). Raise again only a blocking finding neither fixed nor answered with a
reason you accept, and any new defect the diff introduced. A successor's round 1 leaves its predecessor's reviewed
content alone as the prompt says (that branch's own review covered it). `RF summary <scratch>` measures the step: findings per branch, the re-review rate, reviewer minutes.

## Verify, report, scale

The base's Step 6 (adversarial verification), Step 8 (report) and Scale apply as written. Here, additionally:

- **Findings become tracked work in `kb/Work/`** — one note per surviving defect (CLAUDE.md rule 8), never prose
  that evaporates and never a second list. (The branch form's findings file is not a list of open work: it is the
  branch's own review record, answered on the branch before it lands.) `docs/rearchitecture/CONFORMANCE-FIX-QUEUE.md` is only a pointer now.
- Use `ReportFindings` when the host asks for it.
- The comprehensive whole-source pass is owner-scheduled for the conformance milestone.
