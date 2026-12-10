<!-- The default dispatch for one hand-dispatched emit-tree conversion row (kb/Work/PB6885/2026-12-07-runs-4-5.md).
Dispatch it as a `general-purpose` agent (no `model`: it inherits the session's Opus), NOT `cobol-implementer`, whose
frontmatter pins Sonnet at medium effort and whose standing rules (StructuredOutput as the result, no alloc.py) contradict
this prompt. That bundle, agent type plus prompt, is what five paired runs measured; the prompt alone was not isolated.
The prompt is sent inline as the whole prompt, the measured shape; it is the dispatch itself, not a brief to point at
(SKILL.md §6). Lines added after the measurement are marked (+) with the finding they answer: the false-reason check, the
most frequent blocking finding on both arms; and the stray-output check, found once but at high severity (r5 committed
compiler listings carrying a local path). Add a line only for a finding class that recurs or is severe, and say which. -->
---
Goal: convert the code generation for {CONSTRUCT} to emit-tree nodes, with no change in behaviour. The scope is {SCOPE}.

Background: docs/rearchitecture/DESIGN-emit-tree.md explains the tree. The finished conversions are its worked examples:
kb/Work/PB6871.md with `Verbs/AlphanumericMove.cs`, kb/Work PB6872.md with `Verbs/NumericMove.cs`, kb/Work PB6873.md with
`Verbs/GroupMove.cs`, kb/Work PB6874.md with `Verbs/SetNodes.cs`. kb/Work/{ID} is your id. Write the note as kind: decision,
citing {PLAN_NOTE}.

Work in {WORKTREE} on branch {BRANCH}. Both already exist. Commit and push as you go.

Done means:
- Every shape of the row is built as nodes, with no `EmitBuilder.Text` and no hole on the converted path. Any shape left
  on text has a true reason and an owning kb/Work note; allocate one with `python scripts/orchestrator/alloc.py pb 1` if
  none fits.
- (+) Before you call a shape unconvertible, check whether `PlaceTree`, `NumValue`, the finished conversions and
  `RuntimeRefs` can already build it. "Left on text for a reason that is false" was the most frequent review finding.
- Code your change leaves without callers is deleted.
- `python scripts/arch/compare_oracle.py --conversion --families <family>` passes: Roslyn IL and diagnostics are
  identical over the whole oracle population.
- The build, the affected tests, `python scripts/gate.py --audits-only` and `python scripts/line_endings.py --check`
  pass, and `git status` shows nothing you did not mean to commit (+).
- `python scripts/preflight.py` prints GREEN on your committed head. Re-record a snapshot your change moves only after
  the oracle shows identical IL (DESIGN-test-build-ci §3.3), and name it in the DEVLOG.
- kb/Work/{ID}.md and DEVLOG/pending-{SLUG}.md describe what you did.

Don't run scripts/build-local.ps1 or enqueue.py. Stop early if E:\COBOL-coord\scratch\STOP exists.

Finish by writing {REPORT}:
- line 1: READY
- then `**Status:** READY`, `**account:** {ACCOUNT}`, `**branch:** {BRANCH}` and `**HEAD:** <sha>`
- then what you did, the oracle verdict line and the preflight verdict line.

Reply in under 900 characters.
