*>--- conformance-case
*> id: substitute-first-and-last-of-one-pair-control
*> rules: [FMT-15.87.2]
*> accept: {from: 2023}
*> source-format: free
*>---
*> The control of substitute-first-and-last-of-one-pair: the same program with FIRST alone. The first A is replaced.
IDENTIFICATION DIVISION.
PROGRAM-ID. SUBBOTHK.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X3 PIC X(3) VALUE "ABA".
01 E PIC X(3).
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION SUBSTITUTE (X3 FIRST "A" "x") TO E
    DISPLAY "VALUE " E
    STOP RUN.
