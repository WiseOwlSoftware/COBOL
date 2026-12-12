## Entry 4713 — 2026-12-12 12:00 PST — Seven restructuring notes examined: each has a written cause and a plan for one wave

Seven notes of the architecture-review campaign (kb/Work PB1754) were attempted 25 times between them and the planner
refuses each until a diagnosis is written (kb/Work PB6983). This entry records the diagnoses. Each is
`kb/Work/<id>/2026-12-12-examined.md`. No compiler code changes.

| Note | Attempts | Cause | Decision |
|---|---|---|---|
| PB2622 | 11 | Never started: a campaign filed as one wave (1,477 emit calls), always bundled, and its premise names a `diagnostics.json` that does not exist | Five steps. PB2622 is step 1 (the arm on the descriptor record, the seam, the rewriter, 100 sites); PB7040 to PB7043 follow. Opus. |
| PB3252 | 3 | Sixteen members and five mechanisms in one note; one slice landed; other work has since removed most of the leak | Scope rewritten to the six members the contract test still holds. Five land in one wave; PB7050 takes `PicInfo.DefaultInitializer`. Opus. |
| PB6470 | 3 | Step 1 was built twice and was right; the code-read landing check refused it over 27 stored 1985 reads | Land step 1 as built: kb/Work PB6832's rename rule now re-sites all 28 reads (measured). PB7044 to PB7046 are the other three extractions, read-first. |
| PB6543 | 3 | Planned four times against a blocker it had not declared | Lands as is after PB6519: two types move to the store. |
| PB3231 | 2 | Never started: the whole reference funnel in one note, always bundled | Three steps. PB3231 is step 1 (the written reference is complete and the funnel reads it); PB7047 and PB7048 delete the forgers. Opus. |
| PB6519 | 2 | Its blocker PB6520 had not landed | Lands as is: PB6520 has landed, and the move's 3 stored reads re-site (measured). |
| PB6375 | 1 | Built and right; 23 stored 1985 reads refused it | Step 1 moves every member whose read re-sites; PB7049 moves the two that need a re-read. |

Evidence for each row is in its examined file: the report of every attempt, the commits that built PB6470 (4c5f6779f0)
and PB6375 (f4d12b1b5e), and the output of `code_read_landing.py` on scratch branches that made each move
(`E:\COBOL-coord\scratch\acct1-pre\examine-r3-seven\`).

New notes: PB7040 to PB7050 (eleven steps) and PB7067, a planner defect the examination found: a dry campaign plan put
PB2622, its four steps and PB3252 in one group, because a step that shares a file with its blocker joins the blocker's
group. PB7044, PB7045, PB7046 and PB7049 wait on kb/Work PB6510 (an addendum there says so).

DESIGN-architecture-review section 8.3 gains three decomposition paragraphs (the diagnostic arm, `FileControlBinder`,
the written reference) and its `IntrinsicArgumentRules` row names `OperandClass`.

Checks: `python scripts/spec/work.py check` reads "6044 work items, all well-formed".

