## Entry 4597 — 2026-12-09 16:56 PST — PB4696: the NIST-85 crosswalk adjudicates the Sequential I-O module's 484 units

Stage 4, tenth step of the NIST-85 crosswalk (design §6.3, kb/Work PB4696). The re-probe on main b34f044b7d printed
`=== CROSSWALK 85: 5376 of 6685 ISO-language units owed (6896 units in 459 programs: mapped 2571, ambiguous 2285, unmapped 1823,
excluded 217; 6 unenumerated sites) ===`, with 484 SQ units open: 407 under no ANSI-REFERENCE and 6 OBSOLETE flags.

The reading is the Relative I-O tranche's, carried to chapter VII. A unit maps to each sequential-file statement's format and
general rules (§1985:VII.4). It also maps to the RECORD clause when the file's records vary, an OCCURS DEPENDING ON record
included (§1985:VII.3.8.4 GR10). The file's PADDING CHARACTER, RECORD DELIMITER, CODE-SET and LINAGE clauses add their rows, and
so do LINAGE-COUNTER, an OPTIONAL file's OPEN, a FILE STATUS item that the region reads, a USE procedure, and the chapter VII
rows of NIST's own reference.

The SQ programs forced two changes to the region. SQ114A numbers OPEN-TEST-GF-01, WRITE-TEST-GF-01 and READ-TEST-GF-01 alike,
so a test's paragraphs must share its first word as well as its number. A declarative's copy of CCVS's report routines writes
the report file, and that WRITE is CCVS's, not the test's. Before the second change, 19 declarative units carried those
routines' WRITE rows. 468 units map to rows. 16 setup steps that never report and that nothing checks are excluded as
`ccvs-scaffolding`. The six flags each take their element's chapter VII candidates.

The branch review found that a test whose check sits in a USE procedure had been excluded as a setup step when its golden
never reports it. SQ129A's OPEN-TEST-01 opens an absent file for input, and its INPUT procedure checks status 35. SQ212A's
REWRITE-44-1 and 44-2 rewrite a shorter and a longer record, and the procedure on SQ-VS7 checks status 44. The conforming run
stops before reaching them (kb/Work PB367). A region with no check of its own now takes the check of a USE procedure that
follows its statement, reads the file's status and performs a PASS or FAIL. The procedure's reads count as the region's. The
three map to rows, and four reported tests of the same shape (SQ125A, SQ147A, SQ151A and SQ229A) gain the I-O status rows. A
procedure that only fails an unexpected entry (SQ139A's and SQ140A's) checks nothing, so those setup steps stay excluded.

The refuter is a second extraction that shares no code with the adjudicator. It checked 484 units and refuted 0. Its controls
swapped rows, dropped a row and flipped the disposition, and each refuted 484 of 484. Given the first application's
proposals, it refuted exactly the 7 units the review changed. Afterwards `crosswalk.py` printed `mapped 3039, ambiguous 2210,
unmapped 1414, excluded 233` and `5358 of 6669` owed. `--build` kept 2,166 adjudicated entries
verbatim with 0 conflicts, and `--check` was GREEN. 3,624 units remain open: NC 2,400, IX 517, SG 345, DB 219, IC 92 and OB 51.

No code changed. The landing re-verdicts no inventory row, so PB4696 stays open.

