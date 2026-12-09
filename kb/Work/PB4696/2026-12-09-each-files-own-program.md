## Stage 4, eighth step: each file's own program (2026-12-09, wave 20262424 group A)

The reader lead of the Sort-Merge and Source Text Manipulation tranches is fixed at its root: `crosswalk.parse_program` read
a chain file whole.

**Re-probe** (main 2fe0d5dea5). ST101A.cob is 1,128 lines holding three separately compiled programs, `END PROGRAM ST101A.`
at line 576 and `END PROGRAM ST102A.` before ST103A; ST102A.cob and ST103A.cob are corpus files of their own. 50 files hold
more than one PROGRAM-ID: in 38 every later program is a corpus file of its own (ST, SM, RL, IX, IC1xx, OBIC1A, OBSQ3A,
SQ202A), in 7 the later program has no file (IC222A to IC227A and IC237A: the IC222A-1 its first program calls), and in 5
the second is a contained program (IC228A, IC233A to IC235A, IC401M). `crosswalk.py` on main: 7,101 units, ST101A's
SORT-TEST-1 with lines [427, 992] (992 is ST103A's), SM103A's COPY-TEST-5 to 7 SM104A's tests under SM103A's
ANSI-REFERENCE.

**The rule.** A file is a sequence of separately compiled programs, each but the last ended by the end program header
naming it (§1985:VI.2.3.3 GR2), the last by the end of the file (§1985:VI.2.3.3 GR1c); a contained program lies before its
container's header. `crosswalk.separate_programs` splits a file so; `crosswalk.own_program` keeps the first program and every
later one the corpus holds no file of; `parse_program` and `build_program` take the corpus's names (`build_all` passes them),
so no caller can read a chain file whole by omission. Self-test case 24 (planted chain, called program, contained program,
no header); without `own_program` it fails three expectations.

**Re-adjudication.** The rebuild reported 89 conflicts. 74 adjudicated entries were a follower's units in its leader's file
and are dropped: 72 repeat the follower's own adjudicated entry with the same rows; RL108A REL-TEST-003 and RL206A
REL-TEST-014 were held to the leader's ANSI-REFERENCE (`VIII-26 4.5.4`), which RL109A's and RL208A's own text never moves,
so those units stay open in the followers' files for the Relative I-O tranche. 15 joined units keep the leader's line and
lose the follower's clauses and the rows only they gave: ST101A SORT-TEST-1 to 9 and BAD-FILE and ST119A BAD-FILE lose
§1985:XI.4.4.4 GR9 (USING) and GR12 (GIVING), the follower's SORT SORTFILE-1B (ST101A's own SORT has INPUT and OUTPUT
PROCEDURE); SM103A COPY-TEST-1 and 2 lose `1985-GR-IV.7.2.4-p1` (SM104A's COPY on comment lines); SM201A COPY-TEST-11
loses `1985-GR-XII.2.4-4` (SM202A's COPY K1FDA REPLACING); SM101A COPY-TEST-8 loses only SM102A's clauses (same rows). The
script is `E:\COBOL-coord\scratch\w20262424a\reshape.py` (scratch), with `orphans.py` and `compare.py` that classified the
conflicts.

**The followers' bases.** 48 adjudicated entries of six chain followers (ST103A, ST111A, ST114M, ST117A, ST121A, ST124A)
named their chain predecessor's GIVING sort by its line in the leader's file (`SORT SORTFILE-1B at line 646 of ST101A`), a
line of ST102A; each now names the statement's own program and its line there (`at line 70 of ST102A`), the line's text
checked identical in both files (`relocate.py`, scratch). Rows unchanged.

**Result** (`crosswalk.py`): units 7,101 to 6,896; mapped 2,512 to 2,408, ambiguous 2,383 to 2,354, unmapped 1,991 to
1,919, excluded 215; unenumerated 7 to 6 (OBIC1A's was OBIC3A's); the NIST term 5,512 of 6,893 to 5,381 of 6,687
(`=== SUITE 85: INCOMPLETE — rows 777 · points 1006 · NIST 5381 · second compiler 0 · transcription 0 ===`). `--build` keeps
1,517 adjudicated entries verbatim, 0 conflicts; `--check` GREEN.

**What remains** (4,273 open): `python conformance-suite/harness/crosswalk.py` counts them; the 16 `nist:` test-refs and the
NIST axis.

**Sites:** `conformance-suite/harness/crosswalk.py` (`separate_programs`, `own_program`, `parse_program`, `build_program`,
`build_all`), `conformance-suite/harness/selftests/crosswalk/test_crosswalk.py` (`_parse`, `case_24_a_chain_file_holds_its_first_programs_units_and_flags_and_the_programs_it_contains`, and the call sites of
cases 1-3, 10, 16-18, 21), `tests/nist/crosswalk/` (the 25 chain leaders' files: IX101A, IX109A, IX113A, IX201A, OBIC1A,
OBSQ3A, RL101A, RL108A, RL201A, RL206A, RL212A, SM101A, SM103A, SM201A, SM203A, SQ202A, ST101A, ST104A, ST106A, ST109A,
ST112M, ST115A, ST119A, ST122A, ST125A, and the six followers' ST103A, ST111A, ST114M, ST117A, ST121A, ST124A), `docs/rearchitecture/DESIGN-conformance-suite.md` (section 6.3).
