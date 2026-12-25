*>--- conformance-case
*> id: scr-sr-column-plus-on-the-first-item-of-a-group-control
*> rules: [2002-SR-13.16.14.2-13, 2014-SR-13.18.14.2-13, SR-13.18.14.3-13]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> The control of scr-sr-column-plus-on-the-first-item-of-a-group: the same program without the violation;
*> the COLUMN clause of the first elementary item has no PLUS
*> phrase.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRC021.
DATA DIVISION.
SCREEN SECTION.
01  SCR.
    05  SCR-G.
        10  LINE 1 COLUMN 1 VALUE "A".
        10  LINE 3 COLUMN 1 VALUE "B".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
