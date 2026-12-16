---
name: review
description: Use when asked for a code review, architecture review, performance review, or duplication/efficiency analysis of WiseOwl COBOL - a diff, a branch, a pull request or a subsystem - against the project's four review dimensions and its compiler-specific criteria, with adversarial verification.
---

> **Base skill:** `brent-tools:review` (or `tools/claude-skills/skills/review/SKILL.md` when the plugin is not
> loaded) holds the procedure: target, free checks, parallel dimension agents, adversarial verification, sibling sweep,
> report. This overlay adds the project's criteria and wins on conflict. Project context: scale = long-lived,
> consequence = high.

# Review

`PROMPT.md` §4 names the four dimensions. Generic review tooling does not know this project's rules (a `decimal` is
banned, a bound node carrying C# text is a seam violation, a fix without an ISO citation is incomplete); review against
these.

## Free checks first

`python scripts/semgrep/verify.py` mechanizes the invariants of `docs/DESIGN.md` §1.2 (banned numeric types, persisted
byte storage, silent TODOs, raw diagnostic literals, backend neutrality) against `scripts/semgrep/baseline.json`. Do
not spend review effort on what it catches. When a review finds a defect class a pattern could catch, add the rule to
`scripts/semgrep/invariants.yml`.

## The four dimensions

Run them as parallel agents, one per dimension, for a large target; one reviewer handles a single branch's diff.

1. **Architecture.** Layout and naming; single responsibility, no god classes; phase boundaries (no semantics in the
   parser, no codegen in the binder, no runtime logic in compile-time structures); no write-back from a later phase;
   one mechanism per job; backend neutrality (no C# text, Roslyn syntax, mangled identifier or format literal in a
   bound node or `Place`).
2. **Full code review.** `python scripts/spec/drift_rules.py <each changed file>` and every rule it prints. Does the
   code implement the cited ISO rule or a paraphrase of it (`python scripts/spec/cite.py --check` on every citation the
   diff adds)? Do sibling arms agree? Errors fail loudly. Comments and docs are true. Modern C#. No fixed time limit in
   a test (a stopwatch compared to a ceiling measures the host; require a work count, an observed effect or a ratio
   instead; `NoWallClockAssertionDriftTests` enforces it). A change that reaches SORT, MERGE or file I/O tests the
   abnormal and exception paths as fully as the success path; a path with no test is a finding.
3. **Performance.** Hot paths and allocations, data-structure fit, compile throughput, `Span<T>` where a copy is made,
   anything quadratic over the corpus or the symbol table.
4. **Duplication and efficiency.** Repeated logic, two mechanisms for one job, recomputing what the binder resolved. In
   tests and gates too: a test that re-runs a population another test already ran, or a step that redoes an earlier
   step's work, is a duplication finding with its cost as the failure scenario.

## Reviewing a branch or pull request

Read-only. Review `git diff origin/main...<head>` and the code around each hunk with the full-code dimension in full,
the other three where the diff warrants them. For each candidate, try to refute it (run its scenario when cheap); drop
what does not survive. Each finding carries its file and line, a category, a calibrated severity (what it does to a
user's program), a one-line summary and a concrete failure scenario. Return the findings in the report; the branch's
author fixes them.

A probe program runs on the branch's build through `python scripts/orchestrator/run_probe.py --root <your scratch
directory>/runs --std <edition> --tree <worktree> <program.cob>`, a new directory per run.

## After the review

Each confirmed defect the change does not fix becomes a `kb/Work` note. Sweep each confirmed defect for its siblings.
