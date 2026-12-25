*>--- conformance-case
*> id: scr-sr-global-on-a-filler-entry-control
*> rules: [2002-SR-13.15.2-2, 2014-SR-13.17.2-2, SR-13.17.3-2]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> The control of scr-sr-global-on-a-filler-entry: the same program without the violation;
*> the entry with the GLOBAL clause has the screen-name SCR in
*> place of FILLER.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRC004.
DATA DIVISION.
SCREEN SECTION.
01  SCR GLOBAL.
    05  LINE 1 COLUMN 1 VALUE "A".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
