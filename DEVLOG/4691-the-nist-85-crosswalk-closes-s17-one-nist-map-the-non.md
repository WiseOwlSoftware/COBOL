## Entry 4691 — 2026-12-11 20:59 PST — The NIST-85 crosswalk closes S17: one NIST map, the non-support decision, PB7009

PB7009: `Catalog.under(locator)` returned a locator's own rows alone when it had any, so a unit citing X.2.3, VII.2.12 or VI.3.2 never
reached the clause's FMT, SR and GR rows. It now returns the own rows with everything beneath; `rule_rows` still picks a numbered rule
among the locator's own rows (else beneath), and a section alone is exact when its one lead row names it. `crosswalk.py --build` kept
all 5,779 adjudicated entries and changed one mechanical entry (NC107A, IV.4.2.2.2.1, now carries the six rows beneath its lead). Self-test case 27 names the three locators.

PB4696 S17: the 16 `nist:` test-refs of 15 inventory rows are removed and the ref grammar has no `nist` form (refused in
`inventory_schema.py`/`audit_annex_a1.py` and the RepoDrift resolver, a case each); `nist-only` is gone from `completeness.py`; fixtures
that used a NIST ref as the example of a non-spec-derived ref use a characterization ref. The NIST axis counts authoring-owed units only: a unit whose every unmet row is documented non-support is
`awaiting` an implementation (59 units; 445 touch a non-support row), reported apart (term 3,994 to 3,935). Recorded in design 6.3. The witnesses of the remaining owed units are Stage 3 authoring.

