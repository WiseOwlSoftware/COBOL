*>--- conformance-case
*> id: table-value-of-a-group-and-below-it-ok
*> rules: [SR-13.18.63.3-16, SR-13.18.63.3-13, 2002-SR-13.16.61.2-11,
*>    2014-SR-13.18.63.2-12]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of table-value-of-a-group-and-below-it: the same program
*> without the violation, accepted.
IDENTIFICATION DIVISION.
PROGRAM-ID. TBVVC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  T.
    05  G OCCURS 2 VALUES "ABCD" FROM (1).
        10  X PIC X(2).
        10  Y PIC X(2).
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "DONE"
    STOP RUN.
