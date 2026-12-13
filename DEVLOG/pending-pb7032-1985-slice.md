## COBOL-85 suite content: Relative I-O and Indexed I-O (PB7032)

One content slice of the COBOL-85 conformance suite (kb/Work PB7032, sections VIII and IX): 18 new spec-derived tests under
`conformance-suite/cases/VIII.*@1985-*` and `cases/IX.*@1985-*`, no change to the compiler.

**Method.** Each expected output was derived from `specs/ANSI_COBOL_1985.md` before any compiler ran; the I-O status values
come from the I-O Status paragraphs (VIII.1.3.4, IX.1.3.4). Every test passed WiseOwl at the first or second probe: no
WiseOwl defect found. The one real correction went the other way: an indexed REWRITE without INVALID KEY was refused with
COBOL6826 and the compiler was right (§1985:IX.4.6.3 SR3), so the test was fixed.

**Batch 1 (11 tests):** access modes and clause forms (RESERVE with AREA, AREAS and bare; `RELATIVE IS`, `STATUS IS`),
invalid-key and USE for a relative and an indexed file (status 22, 23, 21, 46 and a USE procedure that ends the run),
sequential statements (EXTEND, REWRITE, DELETE, READ INTO, WRITE FROM a function, an OPTIONAL file that is absent: 05, 10,
23), FD record forms, I-O-CONTROL (RERUN with each form, SAME AREA), and duplicate alternate keys (release order kept by
REWRITE of an unchanged key, a changed key placed last among its duplicates). **Batch 2 (7 tests):** an indexed external
file shared by a container and its contained program (§1985:IX.2.4.4 GR5, IX.2.5.4 GR5, IX.2.7.4 GR4), a SORT whose USING
file is a relative or an indexed file read by sequential access with its flagged twin whose file is ACCESS MODE RANDOM
(§1985:VIII.2.4.3 SR4, §1985:IX.2.4.3 SR1; WiseOwl refuses it with COBOL1757), and RERUN-only I-O-CONTROL paragraphs.

**Portability measures that shaped the sources.** The lint reads a status or relative key declared as `STATUS IS` or
`RELATIVE IS` as an item read and never written, so those items carry a VALUE; a START by an ordering relation on a
nonnumeric key needs values that sort alike in ASCII and EBCDIC, so the key is one elementary X(2) with a one-character
REDEFINES and the alternate-key values are digits; a SORT key is numeric.

**Second compiler (GnuCOBOL 3.2 in WSL), 7 failures adjudicated.** `pb7032_relative_invalid_key_and_use_85`: DELETE and REWRITE
of an absent relative record report success (§1985:VIII.4.3.4 GR3). Two FD tests: READ INTO a RECORD VARYING file moves the
whole area, not the DEPENDING length (§1985:VII.3.8.4 GR12). `pb7032_indexed_external_file_85`: the WRITE that creates a
duplicate alternate key ends 00, not 02 (§1985:IX.1.3.4 GRL2.1b). Two RERUN forms tests: GnuCOBOL refuses CLOCK-UNITS and a
condition-name; §1985:VII.2.12.4 GR2 lets an implementor provide only one RERUN form, so these are classed
`non-portable-test`, not a GnuCOBOL defect. Two flagged SORT tests: GnuCOBOL does not diagnose the RANDOM file (outside the
measured population). The two RERUN-only tests keep to the RECORDS form and pass on both.

**Refuters** (read-only `cobol-refuter`, one per batch): batch 1 upheld all 11 lines of output; batch 2 refuted two RERUN
clauses by reading EVERY and OF as required words; they are optional words in the printed format (underlined RERUN, ON,
RECORDS and CLOCK-UNITS only), which the 1985 points catalog also carries. Header fixes taken from both: citation forms
(`GR3`, not `(3)b`; the status list's sub-items are `GRL2.1b`), a stale sentence in two SORT headers, the GR9 argument in the
OPTIONAL-file test.

**Derived records re-recorded:** `wiseowl/status-reads/85.json` (a header edit changes a test's hash, so it is recorded
once, last), `wiseowl/points-inputs.json`, `measurements/gnucobol.json` and the GnuCOBOL baseline.

**What stays owed and why (16 coverage points, no test can earn them).** `omit:AREA` and `omit:AREAS` of `RESERVE n`: the
matcher credits only `omit:AREA+AREAS` (neither) and the two `written:` points. The RELATIVE KEY phrase of VIII.2.4.2 (10
points): the grammar parses `RELATIVE KEY IS data-name` as its own clause, so the `accessModeClause` node the format's
frame reads never holds it. `omit:SAME+RECORD+AREA#2` of the I-O-CONTROL formats: the second `opt` sits inside the `rep` of the
first; no I-O-CONTROL paragraph omits it. These are `coverage.py` and points-catalog defects, reported in the PB7032 report,
not worked around in a test.
