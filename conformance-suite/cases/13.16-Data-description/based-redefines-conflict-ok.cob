*>--- conformance-case
*> id: based-redefines-conflict-ok
*> rules: [2002-SR-13.14.2-3, 2014-SR-13.16.2-3, SR-13.16.3-3]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of based-redefines-conflict:
*> the same program with the violation removed.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPT06-C.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W PIC X(5).
01 B REDEFINES W PIC X(5).
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
