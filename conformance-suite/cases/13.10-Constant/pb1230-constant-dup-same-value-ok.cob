*>--- conformance-case
*> id: pb1230-constant-dup-same-value-ok
*> rules: [2002-SR-13.9.2-9, 2014-SR-13.10.2-9, SR-13.10.3-9]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb1230-constant-dup-same-value:
*> the same program with the violation removed.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPB1230-C.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 K CONSTANT AS 5.
01 K CONSTANT AS 5.
PROCEDURE DIVISION.
MAIN.
    DISPLAY "OK"
    STOP RUN.
