## Stage 4, fifth step: the Sort-Merge module (2026-12-09, wave 20262414 group A)

The 313 open units of ST101A to ST147A (266 in programs that set no ANSI-REFERENCE) are adjudicated: 291 to `rows`, 22
`excluded` (`ccvs-scaffolding`). Design §6.3 carries the paragraph "Stage 4, fifth step: the Sort-Merge module".

**The reading.** A unit's test examines the records one SORT or MERGE statement made available (its PAR-NAME move in that
statement's output procedure; a READ of its GIVING file or a RETURN of its sort file in the unit's window or a paragraph the
window PERFORMs; the program's one sort; or, for a chained program that sorts nothing, the GIVING sort of the chain's program
before it). Its rows are the rules that statement, as written, invokes (§1985:XI.4.4.4 GR2, GR5, GR6 always; GR3, GR7-8, GR9,
GR10-11, GR12 by phrase; §1985:XI.4.1.4 GR1, GR3, GR4, GR5, GR7; GR8-9, GR11 by phrase), the RELEASE and RETURN statements of its
procedures (§1985:XI.4.2.4, XI.4.3.4, by phrase), a SAME RECORD/SORT/SORT-MERGE AREA clause naming its sort file
(§1985:XI.2.5.4 GR1 or GR2), and the chapter XI rows the unit's reference names. Excluded: a file build whose one check is the
program's own count of what it wrote or released, or that checks nothing, and the USE AFTER ERROR/EXCEPTION declarative that
reports any I-O error of an open mode.

**Refuter.** A second extraction sharing no code with the adjudicator: 313 checked, 0 refuted. Controls: every proposal's rows
swapped for another statement's, 313 of 313 refuted; every proposal given another program's statement with its own rows, 313 of
313 refuted (a claimed statement must be tied to every PAR-NAME move of the unit). The adjudicator, the refuter and the controls
are `E:\COBOL-coord\scratch\w20262414a\adjudicate.py`, `refute.py` and `perturb.py` (scratch, as the earlier tranches' were).

**Result** (`crosswalk.py`): mapped 2,038 to 2,329, ambiguous 2,454 to 2,407, unmapped 2,432 to 2,166, excluded 177 to 199; the
NIST term 5,734 of 6,931 to 5,632 of 6,909. `--build` keeps 1,388 adjudicated entries verbatim, 0 conflicts; `--check` GREEN.

**What remains** (4,573 open): NC 2,400, IX 572, SQ 488, SG 345, DB 219, RL 213, SM 109, IC 92, CM 53, OB 51, RW 31; the 16
`nist:` test-refs and the NIST axis.

**A lead for the crosswalk reader.** A chain file (ST101A.cob holds ST101A, ST102A and ST103A; ST106A.cob, ST109A.cob,
ST112M.cob, ST115A.cob, ST119A.cob, ST122A.cob, ST125A.cob likewise) is read as one program, so its unit `SORT-TEST-1` joins
ST101A's test 1 and ST103A's test 1 under ST101A's FEATURE, and the follower's units are listed twice (in the chain file and in
its own ST103A.json). The adjudication maps such a unit to both programs' statements (the overclaim side); whether
`crosswalk.parse_program` should split a file at each PROGRAM-ID is the reader's question, not this tranche's.

**Sites:** `tests/nist/crosswalk/ST*.json` (the 32 files the adjudications changed), `docs/rearchitecture/DESIGN-conformance-suite.md` (section 6.3).
