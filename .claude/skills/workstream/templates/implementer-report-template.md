# {PB} — implementer report (≤ 60 lines; the reviewer and a finisher read every line, so nothing decorative)

**Status:** READY | DONE | SPLIT | PAUSED | GATE-PENDING (+ `**Gate run:** <run directory>`). READY (kb/Work PB6357): your targeted tests, cheap audits and `gate.py --audits-only` are green, the whole-population gate has NOT run, and the branch waits for a train (`train.py`), which carries it only once the `**ready-check:**` line names its HEAD (`ready.py stamp`, yours or the train lane's: the lane's stamp turns the report SPLIT under `## Ready stamp RED at <head>` for a red a finding ties to a path the branch changes); DONE only when a pred told you to gate and it is GREEN · **turns:** N of cap · **worktree:** `<path>` · **branch:** `<branch>` · **base:** `<sha>` · **HEAD:** `<sha>` · **account:** `<the spec's account lane>`
**diffstat:** `git diff --stat <base>..HEAD` last line · **codes used:** COBOL#### (unused ones returned: ####)

(The branch reviewer adds `**Review:** CLEAN <reviewer> <head>` under the Status line through `review_findings.py stamp`
when it has reviewed your DONE branch — MANDATORY-PRACTICES I10, kb/Work PB3027. Never write that line yourself.)

## Reproduced?
Two to four lines: the probe program(s) by path, the BEFORE output, the AFTER output, on this worktree's own build.
State plainly anything in the note that did NOT hold on today's tree.

## Rule
The clause(s) and rule numbers, each with its `cite.py --check` line (`OK §x.y.z n)`), one per line. A determination the
owner may overturn is marked ⚠ DETERMINATION with the reading chosen and the reading rejected.

## Fix shape
Three to six lines: the ONE place the rule now lives, what was deleted, which sibling arms were fixed (answer "which arm
did you fix?" explicitly), and any drift test that pins the shape. Name files only where the reviewer must look.

## For the next implementer (⛔ required — it becomes `orient.py`'s LEARNED section)
One line per source file you changed: `path#Member` — the entry point that now owns the rule, the helper to REUSE
(not copy), and the trap that cost you turns. The same lines go into each note's `## Landing` section, because
`tools/claude-skills/skills/agent-fleet/references/orient.py` reads landed notes, and this is the only way the next wave starts where you finished.

## Goldens
One line each: path · PROGRAM-ID · editions it runs at · how the expected value was derived (rule, not measurement).
Refusals: path · its `wiseowl/diagnostics/<id>.json` `refuse-at` editions · code. (One positive at the introducing edition + one negative below it is the
default; a copy per edition only where the rule's behaviour differs by edition.)

## Owner test requirement (MANDATORY-PRACTICES I11)
For a change that reaches a SORT, MERGE or file I/O path: one line per test of an abnormal or exception path it reaches
(path or test name · the case it covers, from the I11 row's list). Otherwise one line saying why the change reaches none.

## Rows
`record_verdicts` verbatim summary lines (records / rows changed / verdicts / GAP a → b) and the batch path.
Notes flipped (id → status). Rows deliberately NOT closed, each with the residual and its owner.

## Gate
READY: the `=== PREFLIGHT: GREEN — … ===` line of `python scripts/preflight.py` and the `=== GATE AUDITS: GREEN — … ===` line of `python scripts/gate.py --audits-only` at your HEAD verbatim (no READY without it), and the header's `**ready-check:**` line that `python scripts/orchestrator/ready.py stamp <this report>` writes. DONE: the gate's run directory, its three `=== POPULATION` lines and the `=== BUILD-LOCAL GATE: … ===` line
verbatim. Each red on the way named and attributed in one line.

## Self-review
One line per lens — architecture · full code · performance · duplication — naming what was found and fixed, or "nothing".

## Review findings (a REVIEW FINISHER's report only, I10)
One line per finding id from `review_findings.py show <file>`: `R<k>-<n>` · fixed (the commit, and the regression test
or golden) | no_change_needed (the reason the reviewer can check).

## Overlap for the landing
Files a sibling worktree also edits, and the keep-both rule for each.

## New defects (note-ready; ⛔ no kb/Work note created — ids are central)
One paragraph each: title · harm flags · repro · rule + cite line · code site. A lead that shares a root cause with
another lead here or in the register says so, so the registrar can file ONE note.

## Draft DEVLOG paragraph
One paragraph, written as `DEVLOG/pending-<slug>.md`; `enqueue.py land` numbers and stamps it.
