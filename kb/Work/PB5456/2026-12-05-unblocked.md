## 2026-12-05 - unblocked: PB5449's 2002 part is done, so `blocked_by` drops PB5449

kb/Work PB5449's 2002 part landed with this note's change (`kb/Work/PB5449/2026-12-05-the-2002-part.md`; decisions in
kb/Work PB6779), so nothing of the mechanism is owed to 2002 and this note is blocked by nothing.

**What the 2002 dispositions start from, on this tree:**
- `scripts/spec/data/margin-levels-2002.json` (this note's site): 40 paragraphs after a rule, 5 at level 0, now pending
  units (§2002:8.8.1.3.1.3 p2, §2002:15.2 p3 to p6). The 2002 lower bound: 89 clauses pending, 1,771 units pending.
- The candidate of each unit is derived, not stored (decision PB6779 point 4): `python scripts/spec/extract_rule_catalog.py
  --edition 2002 --unit-candidates` writes `TestResults/unit-candidates-2002.json` (today 1,040 of 1,772 units have a
  word-identical 2023 unit, 5 of those decided). Run it at dispatch so the 2023 decisions of that day are in it.
- The importer of the campaign's records is `scripts/spec/import_dispositions.py` (built for 1985 by PB5452); it reads
  1985's units (`extract_rule_catalog.units_1985`) and is not yet wired to an ISO edition's units: the pilot wires it to
  `extract_rule_catalog.units_by_locator(2002, ...)`, one reader, no copy.

**What this note must build that the mechanism leaves to the mint** (decision PB6779 point 5): the ISO CARVE. A decided
level-0 paragraph leaves its rule's text before the regeneration counts it as a row; until the carve exists
`extract_rule_catalog.py --edition 2002 --check` refuses any decided margin paragraph. Whichever of this note and PB5451
(2023) mints first builds it for both.
