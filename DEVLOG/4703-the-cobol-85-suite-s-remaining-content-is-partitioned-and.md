## Entry 4703 — 2026-12-12 01:54 PST — The COBOL-85 suite's remaining content is partitioned and filed (PB7023 to PB7035)

The owner, 2026-12-12: "pickup and finish the 1985 compiler validation test suite ... a superset of the nist validation suite
covering all implemented 1985 iso spec language features". Register and design work only: no test, tool or compiler file changes.

**The gap.** `python conformance-suite/harness/suite_status.py --edition 85` at main b7ab1a4fac reads
`=== SUITE 85: INCOMPLETE — rows 682 · points 1006 · NIST 3935 · awaiting 59 · second compiler 59 · transcription 0 ===`, and
Stages 2, 3 and 4 of `docs/rearchitecture/DESIGN-conformance-suite.md` section 8 had no open note, so `work.py next --cluster
PB3160` offered the orchestrator loop only the revision-3 infrastructure slices (S5, S5b, S10 read `ready`).

**What was measured**, from `obligations.py`, `coverage.py`, `crosswalk.py` and `measurements.py` through a scratch script
(`E:/COBOL-coord/scratch/op1985/k/partition.py`; its shares sum to the line: `CHECK rows 578+104=682 · points 873+133=1006 ·
NIST 3679+256=3935`):
- Rows 682 = refusal-only 319, shared-test 145, accepted-uncleared 104, no-test 96, wiseowl-tree-only 18. So 578 rows need an
  accepted 85-only test written, and 104 are Stage 2's residue.
- The residue is not a lint residue: of the 75 tests that hold those 104 rows, 55 are withdrawn from the portable suite by a
  recorded reason (the native character set 40, margin R 4, the display device 4, a critical I-O status or another implementor's
  action 6, OPEN REVERSED 1) and 20 carry no reason.
- Points 1,006: 133 sit in the eight FMT rows `coverage.NO_FRAME` names, which no test can credit; 873 are owed by tests.
- NIST 3,935: no unit is open; 3,929 are mapped units with an unmet row, 6 are unenumerated sites; 256 wait on residue rows alone.
- Awaiting 59: 57 units on `1985-GR-VII.4.4.4-9`, 2 on `1989-RV-A.2.11.3-1`. Second compiler 59: tests added since PB6054.

**The decision (kb/Work PB7023).** Eight clause-family slices, each owning its family's `@1985` case folders alone: PB7028 (III,
IV: 80 rows, 17 points, 766 NIST units), PB7029 (VI.2 to VI.5: 47, 118, 202), PB7030 (VI.6: 90, 132, 939), PB7031 (VII: 51, 55,
430), PB7032 (VIII, IX: 86, 101, 650), PB7033 (X, XI, XII: 74, 174, 75), PB7034 (XIII: 93, 134, 3), PB7035 (XIV, XV, XVI and the
1989 amendment: 57, 142, 614). Four cross-family notes: PB7024 (the residue, by cause), PB7025 (the second compiler's 59 and why
the term grows back), PB7026 (the 133 uncreditable points, tooling) and PB7027 (the two non-support rows behind `awaiting`).
The slices are by family and not by stage because, for one row, clearing, authoring and NIST subsumption are one piece of work.

**What the content needs from S6 to S18: nothing.** S18's authoring lane (PB4697) builds its dossier from the cross-edition
slices section 12 takes off the 85 path; a 1985 row owes its accepted test alone, and the pilot wrote its tests from the text.
Stage 3 at 85 is the pilot's method with section 6.1's two requirements (the expected result derived first, a refuter). S5
(PB4683), S5b (PB4685) and S10 (PB4689) had waited on PB4696 as the stand-in for the content's last stage and read `ready` when it
landed; their `blocked_by` now names the content notes (PB7024, PB7028 to PB7035), each with an addendum.

**Docs.** Design section 8 carries today's line, the 85 method of Stage 3 and the content notes; section 13 names them where it
said S18 and Stage 4. Addenda: `kb/Work/PB3160/2026-12-12-85-content-slices-filed.md`, `kb/Work/PB4697/2026-12-12-not-on-the-85-path.md`,
and `2026-12-12-waits-on-the-85-content.md` under PB4683, PB4685 and PB4689.

**Verdicts.** `python scripts/spec/work.py check`: `✓ 6031 work items, all well-formed`. `python scripts/spec/work.py next
--cluster PB3160`: `cluster PB3160: 27 open note(s), 12 ready, 15 waiting`, the twelve ready being PB7024 to PB7035.

**Self-review.** Looked for: a share counted twice or not at all (the CHECK line above); a note citing a file that does not exist
(the derivation, the medium entry and the addenda it names were listed); a claim not measured this session (one found and
removed: that the 57 awaiting units were all SQ programs); a `blocked_by` that is not a real prerequisite (the twelve new notes
carry none). The first gate was RED on COMMENT HISTORY ADDED: design sections 8 and 13 named the twelve analysis notes by id,
and a doc may point only at a decision or adjudication note; the design now describes the slices by family and points at PB7023.

