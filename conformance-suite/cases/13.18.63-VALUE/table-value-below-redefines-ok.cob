*>--- conformance-case
*> id: table-value-below-redefines-ok
*> rules: [SR-13.18.63.3-16, SR-13.18.63.3-12, 2002-SR-13.16.61.2-10,
*>    2014-SR-13.18.63.2-11]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of table-value-below-redefines: the same program without the
*> violation, accepted.
IDENTIFICATION DIVISION.
PROGRAM-ID. TBVRC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  A PIC X(4) VALUE "ABCD".
01  B REDEFINES A.
    05  C PIC X OCCURS 4.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "DONE"
    STOP RUN.
