# PB7030 addendum: the slice after 29 tests (28 of them cleared rows)

`partition.py` reads, for the slice, rows 90 to 10, points 132 to 45, NIST 939 to 26 units and 3 sites. What stays and why:

- **VI.6.10.3-1 and -2 (2 rows; NC204M 14 and NC220M 2 units).** The DISPLAY rules whose observable form is DISPLAY UPON a mnemonic-name or DISPLAY of a numeric literal or numeric data item; the suite's portability lint (conformance-suite README 3.3) refuses both, so no accepted test can carry them.
- **VI.6.12 ENTER (3 rows, 3 points).** Wise Owl documents ENTER as unsupported (COBOL7240); a row waits on the implementation.
- **VI.6.24.4 GR3 and the STOP literal rows (5 rows; OBNC1M 9 units, NC302M 1 unit).** The communication of the literal to the operator and the resumption are implementor-defined (§1985:VI.6.24.4 GR4); Wise Owl writes the literal to standard error and GnuCOBOL to standard output, so a test whose expected output is fixed by the spec cannot show it. The test written for it (`pb7030_stop_literal_85`) was refuted on that ground and removed. GR3 (the MCS message purge) needs a message control system.
- **The points and sites of PB7092**: a tool defect, filed.
