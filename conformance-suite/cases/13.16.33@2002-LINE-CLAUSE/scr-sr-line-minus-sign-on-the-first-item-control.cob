*>--- conformance-case
*> id: scr-sr-line-minus-sign-on-the-first-item-control
*> rules: [2002-SR-13.16.33.2-13, 2014-SR-13.18.35.2-13, SR-13.18.35.3-13]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> The control of scr-sr-line-minus-sign-on-the-first-item: the same program without the violation;
*> the LINE clause of the first elementary item has no minus
*> sign.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRC062.
DATA DIVISION.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 VALUE "A".
    05  LINE 3 COLUMN 1 VALUE "B".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
