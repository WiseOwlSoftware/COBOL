*>--- conformance-case
*> id: table-value-with-redefines-ok
*> rules: [SR-13.18.63.3-16, SR-13.18.63.3-12, 2002-SR-13.16.61.2-10,
*>    2014-SR-13.18.63.2-11]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of table-value-with-redefines: the same program without the
*> violation, accepted.
IDENTIFICATION DIVISION.
PROGRAM-ID. TBVSC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  R.
    05  A PIC X(4).
    05  C REDEFINES A PIC X OCCURS 4.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "DONE"
    STOP RUN.
