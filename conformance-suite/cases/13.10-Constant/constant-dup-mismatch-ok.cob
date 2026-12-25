*>--- conformance-case
*> id: constant-dup-mismatch-ok
*> rules: [2002-SR-13.9.2-9, 2014-SR-13.10.2-9, SR-13.10.3-9]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of constant-dup-mismatch:
*> the same program with the violation removed.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGKC07-C.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 K CONSTANT AS 42.
01 K CONSTANT AS 42.
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
