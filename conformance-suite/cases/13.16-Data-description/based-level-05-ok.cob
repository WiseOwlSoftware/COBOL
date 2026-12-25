*>--- conformance-case
*> id: based-level-05-ok
*> rules: [2002-SR-13.14.2-15, 2014-SR-13.16.2-16, SR-13.16.3-16]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of based-level-05:
*> the same program with the violation removed.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPT07-C.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G.
   05 B PIC X(5).
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
