## Entry 4153 — 2026-11-29 17:53 PST — PB6488: COBOL1637 cites each edition's own clause; a ratchet on two-arm Cite calls

Re-probe: a program with `ADD I TO N` (I an index-name) at `--std 2002` and `2014` printed `§2023:8.8.1.1`, `§2023:13.18.38.3 SR7` and `§2023:8.8.4.2.13`.

Fix: `IndexNameRule.NotAnIdentifier/Contexts/ReferenceModificationBounds/NotArithmetic`, the two index-name arithmetic messages in `ExpressionBinder` and the index-pair message in `StatementValidation` pass `y2002` and `y2014` to `Cite`/`CiteRule`: §2002:8.4.2.1.1, §2002:13.16.36.2 SR7, §2002:8.4.2.3.2 SR4, §2002:8.8.1, §2002:8.8.4.1.1.10, and the same in §2014 (13.18.38.2 SR7 for the contexts). Each was checked with `cite.py --check` in its own edition. After the change `--std 2002` prints `§2002:8.8.1 names no index-names; §2002:13.16.36.2 SR7 admits ...`.

Tests: `IndexNameRuleEditionTests` (4 editions x 4 rules), `TwoArmCiteRatchetDriftTests` (counts two-arm `.Cite(`/`.CiteRule(` calls, baseline 671; fails on a rise or a drop without lowering the baseline).

Not done: the other 671 two-arm sites need their 2002 and 2014 clauses; PB6488 stays open and the ratchet pins the count. A required four-arm type was not introduced: filling 671 sites with copies of the 2023 clause would hide the defect the ratchet counts.

