*>--- conformance-case
*> id: scr-sr-background-color-8-control
*> rules: [2002-SR-13.16.4.2-2, 2014-SR-13.18.4.2-2, SR-13.18.4.3-2]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> The control of scr-sr-background-color-8: the same program with the integer 7, the last value of the range, in the
*> BACKGROUND-COLOR clause.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRC015.
DATA DIVISION.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 BACKGROUND-COLOR 7 VALUE "A".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
