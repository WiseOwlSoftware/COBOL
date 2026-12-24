*>--- conformance-case
*> id: constant-dup-mismatch
*> rules: [2002-SR-13.9.2-9, 2014-SR-13.10.2-9, SR-13.10.3-9]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: constant-dup-mismatch-ok
*> source-format: free
*>---
*> ISO 1989:2023 13.10.3 SR9 - a duplicated constant-name shall carry the SAME specification as the
*> prior entry (COBOL1547).
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGKC07.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 K CONSTANT AS 42.
01 K CONSTANT AS 43.  *> <<
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
