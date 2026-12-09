## Stage 4, third and fourth steps: rules read with their kind, and the units whose words name what NIST cites (2026-12-09, wave 20262413 group A)

**Third step, a mechanism of the map.** `crosswalk.parse_reference` read only `GR n` and `(n)`: NIST's syntax rules
(`5.10.3 SR6`, `2.3 (SR8)`) and every member of a rule list after the first (`GR1,2`, `GR9, 10`, `(SR5&6)`, `(3,4)`) went
unread, and a general rule NIST typed on the format subsection (`6.16.2 GR2`, `6.20.2 GR10`, `4.7.2 (GR7)`) was looked for
among the format's rows. A rule token now carries its kind (`Cite.kind`) and its whole list (`rule_numbers`); `rule_rows`
looks a kinded rule up in the same statement's subsection of its kind when the cited one holds none of it, and `by_name`
applies the same reading. Checked on NIST's pages: INITIALIZE GR2 is on VI-92 (NIST VI-91/2), GR5 on VI-93 (NIST VI-92),
PERFORM GR10 on VI-112, START GR7 on VIII-34 (NIST VIII-33). `--build`: 102 units open to rows, 6 SUBTRACT units gain the GR2
they cite, 200 open units carry narrower literal rows; mapped 1,604 to 1,706; NIST term 5,852 to 5,752.

**Fourth step, adjudications.** The 334 open units whose words name the held section their reference cites (`literal-agrees`)
but whose reference names no single rule or only a page: 332 adjudicated to `rows` (every row the reference names; a page
widened to the whole section the words name), each gated on its own test applying the statement (its window or, for a
sub-unit, its test group) or the program declaring the clause. Refuter: a second extraction sharing no code with the first,
332 checked, 0 refuted; its control (every proposal's rows swapped for another subject's) refuted 332 of 332. NC108M's two
`5.3` units (the data description entry) stay open. Mapped 1,706 to 2,038; open units 5,218 to 4,886; NIST term 5,752 to 5,734
(a `rows` unit stays owed until a cleared test witnesses each of its rows). The adjudicator and the refuter are
`E:\COBOL-coord\scratch\w20262413a\adjudicate.py` and `refute.py` (scratch, as the IF tranche's were).

**What remains** (4,886 open): NC 2,400 (mostly references whose subject the words do not name: VI.6.4's common rules,
IV.4.3's language concepts, VI.5.3's data description entry, NIST's `6.15.4` COMPARE units), the programs with no
ANSI-REFERENCE (IX 572, SQ 488, SG 345, ST 313, DB 219, RL 213, SM 109, IC 92, CM 53, OB 51, RW 31), the 16 `nist:` test-refs
and the NIST axis.

**Sites:** `conformance-suite/harness/crosswalk.py` (`_REF_TOKEN`, `rule_numbers`, `Cite`, `parse_reference`, `held`,
`rule_rows`, `by_name`), `conformance-suite/harness/selftests/crosswalk/test_crosswalk.py` (`case_04_a_reference_is_read_as_page_and_section_tokens`, `case_06b_a_held_section_the_words_do_not_name_is_never_believed_but_offers_the_section_they_name`, `case_06c_a_kinded_rule_on_another_kinds_subsection_names_that_statements_rule`),
`tests/nist/crosswalk/*.json` (the files the rebuild and the adjudications changed), `docs/rearchitecture/DESIGN-conformance-suite.md` (section 6.3).
