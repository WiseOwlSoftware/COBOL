*>--- conformance-case
*> id: scr-sr-occurs-group-item-source-is-no-table-control
*> rules: [2002-SR-13.16.36.2-12, 2014-SR-13.18.38.2-13, SR-13.18.38.3-13]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> The control of scr-sr-occurs-group-item-source-is-no-table: the same program with WS-A described as an element of a
*> table of 3 occurrences, the dimension and the number of the group entry.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRC031.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-T.
    05  WS-A PIC X(3) OCCURS 3 TIMES.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 VALUE "A".
    05  OCCURS 3 TIMES.
        10  LINE PLUS 1 COLUMN 1 PIC X(3) USING WS-A.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
