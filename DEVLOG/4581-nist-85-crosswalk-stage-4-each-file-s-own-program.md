## Entry 4581 — 2026-12-09 11:06 PST — NIST-85 crosswalk, Stage 4: each file's own program

PB4696 (the NIST-85 crosswalk, design section 6.3), wave 20262424 group A. The Sort-Merge and Source Text Manipulation
tranches both left the same lead for the reader: `crosswalk.parse_program` read a chain file whole.

**Re-probe.** On main 2fe0d5dea5, ST101A.cob holds ST101A, ST102A and ST103A, each ended by its end program header, and
ST102A.cob and ST103A.cob are corpus files of their own. The crosswalk listed 7,101 units: ST101A's SORT-TEST-1 carried
lines [427, 992], and 992 is ST103A's; SM103A's COPY-TEST-5 to 7 were SM104A's tests under SM103A's ANSI-REFERENCE. Of the 50
files with more than one PROGRAM-ID, 38 are chains or callers whose later programs all have their own files, 7 hold a called
program with no file (IC222A-1), and 5 hold a contained program.

**The fix.** A file is a sequence of separately compiled programs, each but the last ended by the end program header naming
it (§1985:VI.2.3.3 GR2), the last by the end of the file (§1985:VI.2.3.3 GR1c). `crosswalk.separate_programs` splits a file
that way, and `crosswalk.own_program` keeps the first program plus every later one the corpus holds no file of.
`parse_program` and `build_program` now take the corpus's names, so no caller can read a chain whole by leaving them out.
Self-test case 24 plants a chain, a called program, a contained program and a file with no header; with `own_program` removed
it fails three expectations.

**Re-adjudication.** The rebuild reported 89 conflicts. 74 were follower units sitting in a leader's file, and they are
dropped: 72 repeat the follower's own entry with the same rows. The other two (RL109A REL-TEST-003, RL208A REL-TEST-014)
rested on the leader's ANSI-REFERENCE, which the follower's own text never moves, so they stay open. The other 15 joined a
unit of both programs. Each keeps the leader's line and loses the follower's clauses, along with the rows only those clauses
gave. ST101A's ten and ST119A's BAD-FILE lose SORT GR9 and GR12, since their own SORT uses INPUT and OUTPUT PROCEDURE. SM103A
COPY-TEST-1 and 2 lose the IV.7.2.4 row, and SM201A COPY-TEST-11 loses COPY GR4.
The sweep for the same mistake in the followers' own entries found 48 bases in six followers that named their
predecessor's GIVING sort by a line of the leader's file (`at line 646 of ST101A`, a line of ST102A). Each now names the
statement's own program and its line there (`at line 70 of ST102A`), with the line's text checked identical in both files.

**Result.** Units fell from 7,101 to 6,896. Mapped went from 2,512 to 2,408, ambiguous from 2,383 to 2,354 and unmapped from
1,991 to 1,919. The NIST term fell from 5,512 of 6,893 to 5,381 of 6,687 (`=== SUITE 85: INCOMPLETE — rows 777 · points 1006 ·
NIST 5381 · second compiler 0 · transcription 0 ===`). `crosswalk.py --build` kept 1,517 adjudicated entries verbatim with 0
conflicts, `--check` printed `=== CROSSWALK 85: GREEN: 0 problem(s) over 459 programs ===`, and the self-test printed
`PASS (26 cases, 115 expectations)`. The design's section 6.3 gives the mechanical map's new counts and the "Stage 4, eighth
step" paragraph, and `kb/Work/PB4696/2026-12-09-each-files-own-program.md` carries the forensic detail.

