## COBOL-85 suite content: VI.2 to VI.5, 29 accepted 85-only tests (PB7029)

PB7029's slice (the Nucleus's Identification, Environment and Data Division) owed 47 rows, 118 coverage points and 202 NIST
units at branch start. This branch adds 29 tests in the slice's case folders (no existing test touched), each derived from
`specs/ANSI_COBOL_1985.md` before it was run, each citation checked with `cite.py --check`.

Method: 26 tests in the first batch (end program header, identification paragraphs, DATE-COMPILED, SPECIAL-NAMES forms,
REDEFINES, RENAMES, SIGN, SYNCHRONIZED, USAGE, VALUE, data description entry, BLANK WHEN ZERO, level numbers, OCCURS forms,
OBJECT-COMPUTER and SOURCE-COMPUTER forms), then three more (OCCURS DEPENDING ON group operations, RENAMES ranges and
attributes, nested REDEFINES with a condition-name) from the NC247A and NC252A units that no first-batch test was as strict as.
Each passes on WiseOwl and on GnuCOBOL 3.2.0 (WSL) at edition 85; no compiler defect surfaced.

Results (`suite_status.py --edition 85`): points 999 owed to 953; the slice's rows 47 to 0 owed; the slice's NIST share was
read for the NC247A and NC252A units only (the rest of the 15 programs is not read: remainder recorded in the PB7029 addendum).

Points that no valid test can credit (matcher or catalog defects, in the PB7029 addendum): the VI.5.3.2 OCCURS and 66/88
format shape, the VI.4.5.2 leading `alt`, the VI.5.10.2 redefines node without its subject, the VI.5.5.2 omitted name and the
VI.3.4.2 comment-entry tokens.

The portability lint refuses DISPLAY UPON and ordering relations and DISPLAY of numeric items, so SR VI.4.5.3-2 is witnessed
through WRITE ADVANCING a mnemonic-name, and REDEFINES overlay of numeric items is not witnessed by value.

Refuter (cobol-refuter, read-only, one agent over the first 26 tests): no wrong expected line. Cost of the single refuter run:
188031 subagent tokens, 42 tool calls, 936 s for 26 tests (about 7200 tokens and 36 s a test). Findings fixed: the
end-program-header test cited VI.2.4.4 GR2 for a nested layout that only X.2.5.4 GR1 and GR3 and X.2.5.3 SR3 allow (citations
and rules added); the date-compiled test tagged GR VI.3.4.4-1, which no run can show (now SR VI.3.4.3-1); the OCCURS group
test read contents the rule leaves undefined after a count change (the items are now set again after each change). Six
tests depend on implementor-defined names (SWITCH-n, C01, the computer-name) and say so in their comments.

Targeted checks: `generate.py --check` GREEN over 12019 tests; `run.py --editions 85` wiseowl 29 of 29 PASS, gnucobol 29 of 29 PASS;
`coverage.py --edition 85 --record` and `measurements.py record` re-recorded.
