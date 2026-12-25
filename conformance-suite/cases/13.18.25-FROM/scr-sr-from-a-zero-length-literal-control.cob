*>--- conformance-case
*> id: scr-sr-from-a-zero-length-literal-control
*> rules: [SR-13.18.25.3-5, 2014-SR-13.18.25.2-5]
*> accept: {from: 2014}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> The control of scr-sr-from-a-zero-length-literal: the same program with a literal of three characters in the FROM
*> clause.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRC044.
DATA DIVISION.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 PIC X(3) FROM "ABC".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
