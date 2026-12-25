*>--- conformance-case
*> id: scr-sr-occurs-depending-on-control
*> rules: [2002-SR-13.16.36.2-10, 2014-SR-13.18.38.2-11, SR-13.18.38.3-11]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> The control of scr-sr-occurs-depending-on: the same program with the OCCURS clause of the screen item written
*> OCCURS 3 TIMES, the format 1 clause without the DEPENDING phrase.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRC027.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-N PIC 9 VALUE 2.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 VALUE "A".
    05  LINE PLUS 1 COLUMN 1 VALUE "ABC" OCCURS 3 TIMES.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
