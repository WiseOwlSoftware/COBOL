## Stage 4, second step: NIST's renumbering of the Nucleus statements (2026-12-09, wave 20262409 group A)

The clerk's lead (`2026-11-22-pb6049-residue-leads.md`: "a NIST-to-held renumbering table would turn most of the ambiguous
units into mapped ones") is landed as a mechanism of the mechanical map, not as adjudications: CCVS85 numbers chapter VI's
Nucleus statements without the ENTER statement, which the held text prints as VI.6.12 (§1985:VI.6.12.1 p1), so NIST's VI 6.n
for n of 12 or more is the held 6.(n+1). `crosswalk.RENUMBERED` holds the table and `crosswalk.held` applies it to each cite
before the section is resolved; the words-agree check still decides.

**Measured first** (main 31e24061f4, every non-flag unit citing VI 6.n): from 6.12, 696 units' words name the held 6.(n+1)
and none the held 6.n (four INSPECT units citing 6.17 seem to, through INITIAL/INITIALIZE); below 6.12, 194 units' words
name the cited section and none the next; in chapters IV, VI.4, VI.5, VII and X no section shift holds (eleven units name the
next section, each an OPEN or WRITE test citing a CLOSE or USE rule its test also exercises, and one BLANK WHEN ZERO unit
citing VI.5.3).

**Result** (`crosswalk.py --build`, 743 adjudicated entries kept verbatim, 0 conflicts): mapped 1,093 to 1,604, ambiguous
3,399 to 2,888, unmapped 2,432 unchanged; the NIST term 6,341 to 5,852 (`suite_status.py --edition 85`). 511 units moved
`open` to `rows`; 665 stay `ambiguous` with the held section as `literal` (GO TO units, whose words are under four letters;
COMPARE units of IF, whose subject the words do not name). No mechanical `rows` entry changed.

**What remains** (5,852 owed): the open units by module (NC is still the largest, mostly citations of a chapter-heading
subject: VI.6.4's common rules, IV.4.3's language concepts, VI.5.3's data description entry, which need adjudication with a
refuter), the by-feature maps for the programs with no ANSI-REFERENCE (IX, SQ, SG, ST, DB, RL, SM, CM), the 16 `nist:`
test-refs and the NIST axis.

**Sites:** `conformance-suite/harness/crosswalk.py` (`RENUMBERED`, `held`, `resolve`, `by_name`), `conformance-suite/harness/selftests/crosswalk/test_crosswalk.py` (`case_05_a_unit_maps_to_its_rows_only_when_the_reference_and_its_words_agree`, `case_06_nists_numbering_of_the_nucleus_statements_is_carried_to_the_held_texts`, `case_06b_a_held_section_the_words_do_not_name_is_never_believed_but_offers_the_section_they_name`),
`tests/nist/crosswalk/NC*.json` and `OB*.json` (the 36 files the rebuild changed: 35 NC, 1 OB), `docs/rearchitecture/DESIGN-conformance-suite.md` (section 6.3).
