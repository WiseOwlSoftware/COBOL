*>--- conformance-case
*> id: scr-sr-foreground-color-8-control
*> rules: [2002-SR-13.16.21.2-2, 2014-SR-13.18.23.2-2, SR-13.18.23.3-2]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> The control of scr-sr-foreground-color-8: the same program without the violation;
*> the color number is 7 in place of 8.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRC016.
DATA DIVISION.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 FOREGROUND-COLOR 7 VALUE "A".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
