**2026-12-10: the lint reads ordering relations, SORT/MERGE keys, SEARCH ALL keys and alphanumeric THRU ranges.** Landed on the
finish-1985 branch: `cobol_source.ordering_issues` (wired in generate.py) refuses a nonnumeric ordering relation, a SORT/MERGE
key without a fixed COLLATING SEQUENCE, a SEARCH ALL ordered key and an alphanumeric THRU range (88 VALUE, EVALUATE WHEN),
unless the program's alphabet is STANDARD-1/2 (§1985:VI.4.4.4 GR6, GR7, GR8); `_constant_values` no longer treats FILE STATUS /
RELATIVE KEY items as constants (R4-1). Sweep: 143 tests refused; 116 fixed by declaring `ALPHABET ISO-SEQ IS STANDARD-1` as
the program collating sequence (Wise Owl 155 of 155 PASS, GnuCOBOL verdicts unchanged); 27 (alphabet/PCS/COPY/multi-unit
programs) restored to `portable: unverified` and their 29 baseline entries removed. Self-tests and DESIGN-conformance-suite.md
section 3.3 updated.

Not done, the exact next steps: R4-2 (ORD(CHAR(n)) bound: the standard gives no position count for the native sequence; needs a
decision), PB6904's lint gaps (symbolic character through MOVE, CLASS THRU, uninitialized-read item), and START ... KEY
ordering on an indexed key. Status stays `half`.
